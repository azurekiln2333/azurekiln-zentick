import common from '@ohos.app.ability.common';
import UIAbility from '@ohos.app.ability.UIAbility';
import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import util from '@ohos.util';
import {
  AbilityAware,
  AbilityPluginBinding,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult
} from '@ohos/flutter_ohos';

const CHANNEL = 'qfliclock/config_file';

export default class ConfigFilePickerPlugin implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;
  private ability: UIAbility | null = null;

  getUniqueClassName(): string {
    return 'ConfigFilePickerPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL);
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.channel?.setMethodCallHandler(null);
    this.channel = null;
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    this.ability = binding.getAbility();
  }

  onDetachedFromAbility(): void {
    this.ability = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    if (call.method === 'exportConfig') {
      this.exportConfig(call.args as string, result);
    } else if (call.method === 'importConfig') {
      this.importConfig(result);
    } else {
      result.notImplemented();
    }
  }

  private async exportConfig(source: string, result: MethodResult): Promise<void> {
    const ability = this.ability;
    if (ability == null) {
      result.error('ABILITY_UNAVAILABLE', 'System file picker is unavailable.', null);
      return;
    }

    try {
      const documentPicker = new picker.DocumentViewPicker(ability.context as common.UIAbilityContext);
      const uris = await documentPicker.save({
        newFileNames: ['zentick-config.json'],
        fileSuffixChoices: ['JSON|.json']
      });
      const uri = uris[0];
      if (uri == null || uri.length === 0) {
        result.success(null);
        return;
      }

      const file = await fs.open(
        uri,
        fs.OpenMode.WRITE_ONLY | fs.OpenMode.CREATE | fs.OpenMode.TRUNC
      );
      try {
        fs.writeSync(file.fd, source);
      } finally {
        await fs.close(file);
      }
      result.success(uri);
    } catch (error) {
      result.error('EXPORT_FAILED', this.errorMessage(error), null);
    }
  }

  private async importConfig(result: MethodResult): Promise<void> {
    const ability = this.ability;
    if (ability == null) {
      result.error('ABILITY_UNAVAILABLE', 'System file picker is unavailable.', null);
      return;
    }

    try {
      const documentPicker = new picker.DocumentViewPicker(ability.context as common.UIAbilityContext);
      const uris = await documentPicker.select({
        fileSuffixFilters: ['JSON|.json'],
        maxSelectNumber: 1
      });
      const uri = uris[0];
      if (uri == null || uri.length === 0) {
        result.success(null);
        return;
      }

      const file = await fs.open(uri, fs.OpenMode.READ_ONLY);
      let source: string;
      try {
        const size = (await fs.stat(file.fd)).size;
        const buffer = new ArrayBuffer(size);
        const bytesRead = fs.readSync(file.fd, buffer);
        source = util.TextDecoder.create('utf-8', { fatal: true }).decodeToString(
          new Uint8Array(buffer, 0, bytesRead)
        );
      } finally {
        await fs.close(file);
      }
      result.success(source);
    } catch (error) {
      result.error('IMPORT_FAILED', this.errorMessage(error), null);
    }
  }

  private errorMessage(error: Object): string {
    return error instanceof Error ? error.message : String(error);
  }
}
