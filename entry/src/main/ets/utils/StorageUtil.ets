import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { UserSession } from './UserSession';

const STORAGE_NAME = 'book_reader_storage';

interface ReadingProgress {
  bookId: string;
  chapterIndex: number;
  pageIndex: number;
  fontSize: number;
  theme: string;
  readingMode: string;
  autoScrollSpeed: number;
  lineSpacing: number;
}

export interface Bookmark {
  id: string;
  bookId: string;
  chapterIndex: number;
  pageIndex: number;
  title: string;
  content: string;
  timestamp: number;
}

export class StorageUtil {
  private static instance: StorageUtil;
  private preferences: preferences.Preferences | null = null;
  private saveQueue: Map<string, ReadingProgress> = new Map();
  private flushTimeout: number | null = null;
  private abilityContext: common.UIAbilityContext | null = null;

  private constructor() {}

  public static getInstance(): StorageUtil {
    if (!StorageUtil.instance) {
      StorageUtil.instance = new StorageUtil();
    }
    return StorageUtil.instance;
  }

  // 设置abilityContext
  public setAbilityContext(context: common.UIAbilityContext): void {
    this.abilityContext = context;
  }

  // 初始化preferences实例
  private async initPreferences(): Promise<preferences.Preferences> {
    if (!this.preferences && this.abilityContext) {
      this.preferences = await preferences.getPreferences(this.abilityContext, STORAGE_NAME);
    }
    return this.preferences as preferences.Preferences;
  }

  // 生成带用户ID的key
  private getUserKey(key: string): string {
    const userSession = UserSession.getInstance();
    const userId = userSession.getCurrentUserId();
    if (userId) {
      return `user_${userId}_${key}`;
    }
    return key;
  }

  // 保存阅读进度（批量保存）
  public async saveProgress(bookId: string, chapterIndex: number, pageIndex: number, fontSize: number, theme: string, readingMode: string = 'page', autoScrollSpeed: number = 3, lineSpacing: number = 1.5): Promise<boolean> {
    try {
      const progress: ReadingProgress = {
        bookId,
        chapterIndex,
        pageIndex,
        fontSize,
        theme,
        readingMode,
        autoScrollSpeed,
        lineSpacing
      };

      const userKey = this.getUserKey(bookId);
      
      // 加入保存队列
      this.saveQueue.set(userKey, progress);

      // 延迟批量保存，避免频繁IO操作
      this.scheduleFlush();

      return true;
    } catch (error) {
      console.error('保存阅读进度失败:', error);
      return false;
    }
  }

  // 调度批量保存
  private scheduleFlush(): void {
    if (this.flushTimeout) {
      clearTimeout(this.flushTimeout);
    }

    // 300ms后执行批量保存
    this.flushTimeout = setTimeout(async () => {
      await this.flushSaveQueue();
    }, 300);
  }

  // 执行批量保存
  private async flushSaveQueue(): Promise<void> {
    if (this.saveQueue.size === 0) return;

    try {
      const preferencesInstance = await this.initPreferences();

      // 批量写入
      const entries = this.saveQueue.entries();
      for (const entry of entries) {
        const bookId = entry[0];
        const progress = entry[1];
        await preferencesInstance.put(bookId, JSON.stringify(progress));
      }

      // 一次性flush
      await preferencesInstance.flush();

      // 清空队列
      this.saveQueue.clear();
    } catch (error) {
      console.error('批量保存失败:', error);
    }
  }

  // 加载阅读进度
  public async loadProgress(bookId: string): Promise<ReadingProgress | null> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey(bookId);

      const progressValue = await preferencesInstance.get(userKey, '');
      const progressStr = String(progressValue);
      if (progressStr) {
        return JSON.parse(progressStr) as ReadingProgress;
      }
      return null;
    } catch (error) {
      console.error('加载阅读进度失败:', error);
      return null;
    }
  }

  // 清除阅读进度
  public async clearProgress(bookId: string): Promise<boolean> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey(bookId);

      await preferencesInstance.delete(userKey);
      await preferencesInstance.flush();

      // 从保存队列中移除
      this.saveQueue.delete(userKey);

      return true;
    } catch (error) {
      console.error('清除阅读进度失败:', error);
      return false;
    }
  }

  // 手动触发保存
  public async forceSave(): Promise<void> {
    if (this.flushTimeout) {
      clearTimeout(this.flushTimeout);
      this.flushTimeout = null;
    }
    await this.flushSaveQueue();
  }

  // 加载书签
  public async loadBookmarks(bookId: string): Promise<Bookmark[]> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey(`${bookId}_bookmarks`);
      const bookmarksJson = await preferencesInstance.get(userKey, '[]');
      return JSON.parse(bookmarksJson as string) as Bookmark[];
    } catch (error) {
      console.error('加载书签失败:', error);
      return [];
    }
  }

  // 保存书签
  public async saveBookmarks(bookId: string, bookmarks: Bookmark[]): Promise<boolean> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey(`${bookId}_bookmarks`);
      await preferencesInstance.put(userKey, JSON.stringify(bookmarks));
      await preferencesInstance.flush();
      return true;
    } catch (error) {
      console.error('保存书签失败:', error);
      return false;
    }
  }

  // 加载搜索记录
  public async loadSearchHistory(): Promise<string[]> {
    try {
      console.log('StorageUtil: 开始加载搜索历史');
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey('search_history');
      console.log('StorageUtil: 使用的key:', userKey);
      const historyJson = await preferencesInstance.get(userKey, '[]');
      console.log('StorageUtil: 从preferences获取到的原始数据:', historyJson);
      const result = JSON.parse(historyJson as string) as string[];
      console.log('StorageUtil: 解析后的搜索历史:', result);
      return result;
    } catch (error) {
      console.error('加载搜索记录失败:', error);
      return [];
    }
  }

  // 保存搜索记录
  public async saveSearchHistory(history: string[]): Promise<boolean> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey('search_history');
      await preferencesInstance.put(userKey, JSON.stringify(history));
      await preferencesInstance.flush();
      return true;
    } catch (error) {
      console.error('保存搜索记录失败:', error);
      return false;
    }
  }

  // 添加搜索记录
  public async addSearchHistory(searchText: string): Promise<void> {
    if (!searchText || searchText.trim() === '') {
      return;
    }

    const trimmedText = searchText.trim();
    const history = await this.loadSearchHistory();
    
    // 如果已存在，先移除
    const filteredHistory = history.filter(item => item !== trimmedText);
    
    // 添加到最前面
    filteredHistory.unshift(trimmedText);
    
    // 最多保存10条记录
    const limitedHistory = filteredHistory.slice(0, 10);
    
    await this.saveSearchHistory(limitedHistory);
  }

  // 清除搜索记录
  public async clearSearchHistory(): Promise<boolean> {
    try {
      const preferencesInstance = await this.initPreferences();
      const userKey = this.getUserKey('search_history');
      await preferencesInstance.delete(userKey);
      await preferencesInstance.flush();
      return true;
    } catch (error) {
      console.error('清除搜索记录失败:', error);
      return false;
    }
  }
}
