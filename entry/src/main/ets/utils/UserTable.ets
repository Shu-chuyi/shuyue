import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface User {
  id?: number
  username: string
  password: string
  created_at?: number
  signature?: string
  avatar?: string
}

interface GeneratedTypeLiteralInterface_1 {
  success: boolean;
  message: string;
  userId?: number;
}

interface GeneratedTypeLiteralInterface_2 {
  success: boolean;
  message: string;
  user?: User;
}

interface GeneratedTypeLiteralInterface_3 {
  success: boolean;
  message: string;
}

export class UserTable {
  private static instance: UserTable
  
  private constructor() {}

  public static getInstance(): UserTable {
    if (!UserTable.instance) {
      UserTable.instance = new UserTable()
    }
    return UserTable.instance
  }

  // 用户注册
  public async register(username: string, password: string): Promise<GeneratedTypeLiteralInterface_1> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      // 检查用户名是否已存在
      const existingUser = await this.getUserByUsername(username)
      if (existingUser) {
        return { success: false, message: '用户名已存在' }
      }

      // 插入新用户
      const valueBucket: relationalStore.ValuesBucket = {
        username: username,
        password: password
      }

      const rowId = await store.insert('users', valueBucket)
      
      if (rowId > 0) {
        return { success: true, message: '注册成功', userId: rowId }
      } else {
        return { success: false, message: '注册失败' }
      }
    } catch (error) {
      console.error('用户注册失败:', error)
      return { success: false, message: '注册失败，请重试' }
    }
  }

  // 用户登录
  public async login(username: string, password: string): Promise<GeneratedTypeLiteralInterface_2> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('users')
      predicates.equalTo('username', username)
      predicates.equalTo('password', password)

      const resultSet = await store.query(predicates)
      
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        const user: User = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          username: resultSet.getString(resultSet.getColumnIndex('username')),
          password: resultSet.getString(resultSet.getColumnIndex('password')),
          created_at: resultSet.getLong(resultSet.getColumnIndex('created_at')),
          signature: resultSet.getString(resultSet.getColumnIndex('signature')),
          avatar: resultSet.getString(resultSet.getColumnIndex('avatar'))
        }
        resultSet.close()
        
        return { success: true, message: '登录成功', user: user }
      } else {
        resultSet.close()
        return { success: false, message: '用户名或密码错误' }
      }
    } catch (error) {
      console.error('用户登录失败:', error)
      return { success: false, message: '登录失败，请重试' }
    }
  }

  // 根据用户名获取用户
  public async getUserByUsername(username: string): Promise<User | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('users')
      predicates.equalTo('username', username)

      const resultSet = await store.query(predicates)
      
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        const user: User = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          username: resultSet.getString(resultSet.getColumnIndex('username')),
          password: resultSet.getString(resultSet.getColumnIndex('password')),
          created_at: resultSet.getLong(resultSet.getColumnIndex('created_at')),
          signature: resultSet.getString(resultSet.getColumnIndex('signature')),
          avatar: resultSet.getString(resultSet.getColumnIndex('avatar'))
        }
        resultSet.close()
        return user
      } else {
        resultSet.close()
        return null
      }
    } catch (error) {
      console.error('获取用户失败:', error)
      return null
    }
  }

  // 根据用户ID获取用户
  public async getUserById(userId: number): Promise<User | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('users')
      predicates.equalTo('id', userId)

      const resultSet = await store.query(predicates)
      
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        const user: User = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          username: resultSet.getString(resultSet.getColumnIndex('username')),
          password: resultSet.getString(resultSet.getColumnIndex('password')),
          created_at: resultSet.getLong(resultSet.getColumnIndex('created_at')),
          signature: resultSet.getString(resultSet.getColumnIndex('signature')),
          avatar: resultSet.getString(resultSet.getColumnIndex('avatar'))
        }
        resultSet.close()
        return user
      } else {
        resultSet.close()
        return null
      }
    } catch (error) {
      console.error('获取用户失败:', error)
      return null
    }
  }

  // 修改密码
  public async changePassword(userId: number, oldPassword: string, newPassword: string): Promise<GeneratedTypeLiteralInterface_3> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      // 验证旧密码
      const user = await this.getUserById(userId)
      if (!user || user.password !== oldPassword) {
        return { success: false, message: '原密码错误' }
      }

      // 更新密码
      const valueBucket: relationalStore.ValuesBucket = {
        password: newPassword
      }

      const predicates = new relationalStore.RdbPredicates('users')
      predicates.equalTo('id', userId)

      const rowsAffected = await store.update(valueBucket, predicates)
      
      if (rowsAffected > 0) {
        return { success: true, message: '密码修改成功' }
      } else {
        return { success: false, message: '密码修改失败' }
      }
    } catch (error) {
      console.error('修改密码失败:', error)
      return { success: false, message: '密码修改失败，请重试' }
    }
  }

  // 更新用户信息
  public async updateUserInfo(userId: number, username?: string, signature?: string, avatar?: string): Promise<GeneratedTypeLiteralInterface_2> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const valueBucket: relationalStore.ValuesBucket = {}
      if (username !== undefined) {
        valueBucket.username = username
      }
      if (signature !== undefined) {
        valueBucket.signature = signature
      }
      if (avatar !== undefined) {
        valueBucket.avatar = avatar
      }

      if (Object.keys(valueBucket).length === 0) {
        return { success: false, message: '没有需要更新的信息' }
      }

      const predicates = new relationalStore.RdbPredicates('users')
      predicates.equalTo('id', userId)

      const rowsAffected = await store.update(valueBucket, predicates)
      
      if (rowsAffected > 0) {
        const updatedUser = await this.getUserById(userId)
        return { success: true, message: '信息更新成功', user: updatedUser !== null ? updatedUser : undefined }
      } else {
        return { success: false, message: '信息更新失败' }
      }
    } catch (error) {
      console.error('更新用户信息失败:', error)
      return { success: false, message: '信息更新失败，请重试' }
    }
  }

  // 获取所有用户（调试用）
  public async getAllUsers(): Promise<User[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('users')
      const resultSet = await store.query(predicates)
      
      const users: User[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const user: User = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            username: resultSet.getString(resultSet.getColumnIndex('username')),
            password: resultSet.getString(resultSet.getColumnIndex('password')),
            created_at: resultSet.getLong(resultSet.getColumnIndex('created_at')),
            signature: resultSet.getString(resultSet.getColumnIndex('signature')),
            avatar: resultSet.getString(resultSet.getColumnIndex('avatar'))
          }
          users.push(user)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return users
    } catch (error) {
      console.error('获取用户列表失败:', error)
      return []
    }
  }
} 