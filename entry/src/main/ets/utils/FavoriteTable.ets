import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface Favorite {
  id?: number
  user_id: number
  book_index: number
  created_at?: number
}

interface GeneratedTypeLiteralInterface_1 {
  success: boolean;
  message: string;
}

interface GeneratedTypeLiteralInterface_2 {
  success: boolean;
  message: string;
}

interface GeneratedTypeLiteralInterface_3 {
  success: boolean;
  message: string;
  isFavorited: boolean;
}

export class FavoriteTable {
  private static instance: FavoriteTable
  
  private constructor() {}

  public static getInstance(): FavoriteTable {
    if (!FavoriteTable.instance) {
      FavoriteTable.instance = new FavoriteTable()
    }
    return FavoriteTable.instance
  }

  // 添加收藏
  public async addFavorite(userId: number, bookIndex: number): Promise<GeneratedTypeLiteralInterface_1> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      // 检查是否已经收藏
      const isFavorited = await this.isFavorited(userId, bookIndex)
      if (isFavorited) {
        return { success: false, message: '已经收藏过这本书了' }
      }

      // 插入收藏记录
      const valueBucket: relationalStore.ValuesBucket = {
        user_id: userId,
        book_index: bookIndex
      }

      const rowId = await store.insert('favorites', valueBucket)
      
      if (rowId > 0) {
        return { success: true, message: '收藏成功' }
      } else {
        return { success: false, message: '收藏失败' }
      }
    } catch (error) {
      console.error('添加收藏失败:', error)
      return { success: false, message: '收藏失败，请重试' }
    }
  }

  // 取消收藏
  public async removeFavorite(userId: number, bookIndex: number): Promise<GeneratedTypeLiteralInterface_2> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('favorites')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('book_index', bookIndex)

      const rowsAffected = await store.delete(predicates)
      
      if (rowsAffected > 0) {
        return { success: true, message: '取消收藏成功' }
      } else {
        return { success: false, message: '取消收藏失败' }
      }
    } catch (error) {
      console.error('取消收藏失败:', error)
      return { success: false, message: '取消收藏失败，请重试' }
    }
  }

  // 检查是否已收藏
  public async isFavorited(userId: number, bookIndex: number): Promise<boolean> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('favorites')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('book_index', bookIndex)

      const resultSet = await store.query(predicates)
      
      const isFavorited = resultSet.rowCount > 0
      resultSet.close()
      
      return isFavorited
    } catch (error) {
      console.error('检查收藏状态失败:', error)
      return false
    }
  }

  // 获取用户的所有收藏
  public async getUserFavorites(userId: number): Promise<number[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('favorites')
      predicates.equalTo('user_id', userId)
      predicates.orderByDesc('created_at')

      const resultSet = await store.query(predicates)
      
      const bookIndexes: number[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const bookIndex = resultSet.getLong(resultSet.getColumnIndex('book_index'))
          bookIndexes.push(bookIndex)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return bookIndexes
    } catch (error) {
      console.error('获取用户收藏失败:', error)
      return []
    }
  }

  // 获取用户收藏的详细信息
  public async getUserFavoritesWithDetails(userId: number): Promise<Favorite[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('favorites')
      predicates.equalTo('user_id', userId)
      predicates.orderByDesc('created_at')

      const resultSet = await store.query(predicates)
      
      const favorites: Favorite[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const favorite: Favorite = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            user_id: resultSet.getLong(resultSet.getColumnIndex('user_id')),
            book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
            created_at: resultSet.getLong(resultSet.getColumnIndex('created_at'))
          }
          favorites.push(favorite)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return favorites
    } catch (error) {
      console.error('获取用户收藏详情失败:', error)
      return []
    }
  }

  // 获取收藏数量
  public async getFavoriteCount(userId: number): Promise<number> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('favorites')
      predicates.equalTo('user_id', userId)

      const resultSet = await store.query(predicates)
      
      const count = resultSet.rowCount
      resultSet.close()
      
      return count
    } catch (error) {
      console.error('获取收藏数量失败:', error)
      return 0
    }
  }

  // 切换收藏状态（收藏/取消收藏）
  public async toggleFavorite(userId: number, bookIndex: number): Promise<GeneratedTypeLiteralInterface_3> {
    try {
      const isFavorited = await this.isFavorited(userId, bookIndex)
      
      if (isFavorited) {
        const result = await this.removeFavorite(userId, bookIndex)
        return { success: result.success, message: result.message, isFavorited: false }
      } else {
        const result = await this.addFavorite(userId, bookIndex)
        return { success: result.success, message: result.message, isFavorited: true }
      }
    } catch (error) {
      console.error('切换收藏状态失败:', error)
      return { success: false, message: '操作失败，请重试', isFavorited: false }
    }
  }
} 