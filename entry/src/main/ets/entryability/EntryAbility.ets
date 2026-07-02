import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { DatabaseManager } from '../utils/DatabaseManager';
import { UserSession } from '../utils/UserSession';
import { StorageUtil } from '../utils/StorageUtil';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
    
    // 初始化数据库和用户会话
    this.initializeApplication();
  }

  private async initializeApplication(): Promise<void> {
    try {
      // 初始化数据库
      const dbSuccess = await DatabaseManager.getInstance().initDatabase(this.context);
      if (dbSuccess) {
        hilog.info(DOMAIN, 'testTag', '数据库初始化成功');
      } else {
        hilog.error(DOMAIN, 'testTag', '数据库初始化失败');
      }

      // 初始化用户会话
      await UserSession.getInstance().initPreferences(this.context);
      hilog.info(DOMAIN, 'testTag', '用户会话初始化完成');
      
      // 初始化StorageUtil
      StorageUtil.getInstance().setAbilityContext(this.context);
      hilog.info(DOMAIN, 'testTag', 'StorageUtil初始化完成');
    } catch (error) {
      hilog.error(DOMAIN, 'testTag', '应用初始化失败: %{public}s', JSON.stringify(error));
    }
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 启动开屏页面
    windowStage.loadContent('pages/Splash', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}