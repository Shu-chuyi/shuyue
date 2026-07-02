import preferences from '@ohos.data.preferences'
import { User } from './UserTable'

export class UserSession {
  private static instance: UserSession
  private currentUser: User | null = null
  private preferencesStore: preferences.Preferences | null = null
  
  private constructor() {}

  public static getInstance(): UserSession {
    if (!UserSession.instance) {
      UserSession.instance = new UserSession()
    }
    return UserSession.instance
  }

  // 初始化偏好设置
  public async initPreferences(context: Context): Promise<void> {
    try {
      this.preferencesStore = await preferences.getPreferences(context, 'user_session')
      await this.loadUserFromPreferences()
    } catch (error) {
      console.error('初始化用户会话失败:', error)
    }
  }

  // 设置当前用户
  public setCurrentUser(user: User): void {
    this.currentUser = user
    this.saveUserToPreferences()
  }

  // 获取当前用户
  public getCurrentUser(): User | null {
    return this.currentUser
  }

  // 获取当前用户ID
  public getCurrentUserId(): number | null {
    return this.currentUser?.id || null
  }

  // 检查是否已登录
  public isLoggedIn(): boolean {
    return this.currentUser !== null
  }

  // 退出登录
  public logout(): void {
    this.currentUser = null
    this.clearUserFromPreferences()
  }

  // 保存用户信息到偏好设置
  private async saveUserToPreferences(): Promise<void> {
    if (!this.preferencesStore || !this.currentUser) {
      return
    }

    try {
      await this.preferencesStore.put('user_id', this.currentUser.id || 0)
      await this.preferencesStore.put('username', this.currentUser.username)
      await this.preferencesStore.put('password', this.currentUser.password)
      await this.preferencesStore.put('created_at', this.currentUser.created_at || 0)
      await this.preferencesStore.put('signature', this.currentUser.signature || '')
      await this.preferencesStore.put('avatar', this.currentUser.avatar || '')
      await this.preferencesStore.flush()
    } catch (error) {
      console.error('保存用户信息失败:', error)
    }
  }

  // 从偏好设置加载用户信息
  private async loadUserFromPreferences(): Promise<void> {
    if (!this.preferencesStore) {
      return
    }

    try {
      const userId = await this.preferencesStore.get('user_id', 0) as number
      const username = await this.preferencesStore.get('username', '') as string
      
      if (userId > 0 && username) {
        const password = await this.preferencesStore.get('password', '') as string
        const createdAt = await this.preferencesStore.get('created_at', 0) as number
        const signature = await this.preferencesStore.get('signature', '') as string
        const avatar = await this.preferencesStore.get('avatar', '') as string
        
        this.currentUser = {
          id: userId,
          username: username,
          password: password,
          created_at: createdAt,
          signature: signature,
          avatar: avatar
        }
      }
    } catch (error) {
      console.error('加载用户信息失败:', error)
    }
  }

  // 清除偏好设置中的用户信息
  private async clearUserFromPreferences(): Promise<void> {
    if (!this.preferencesStore) {
      return
    }

    try {
      await this.preferencesStore.delete('user_id')
      await this.preferencesStore.delete('username')
      await this.preferencesStore.delete('password')
      await this.preferencesStore.delete('created_at')
      await this.preferencesStore.delete('signature')
      await this.preferencesStore.delete('avatar')
      await this.preferencesStore.flush()
    } catch (error) {
      console.error('清除用户信息失败:', error)
    }
  }

  // 更新当前用户信息（例如修改密码后）
  public updateCurrentUser(updatedUser: User): void {
    if (this.currentUser && updatedUser.id === this.currentUser.id) {
      this.currentUser = {
        id: updatedUser.id || this.currentUser.id,
        username: updatedUser.username || this.currentUser.username,
        password: updatedUser.password || this.currentUser.password,
        created_at: updatedUser.created_at || this.currentUser.created_at,
        signature: updatedUser.signature !== undefined ? updatedUser.signature : this.currentUser.signature,
        avatar: updatedUser.avatar !== undefined ? updatedUser.avatar : this.currentUser.avatar
      }
      this.saveUserToPreferences()
    }
  }
} 