import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface BorrowRecord {
  id?: number
  user_id: number
  book_index: number
  borrow_date?: number
  return_date?: number
  status: number // 1: 已加入, 0: 已删除
}

interface GeneratedTypeLiteralInterface_1 {
  success: boolean;
  message: string;
}

interface GeneratedTypeLiteralInterface_2 {
  success: boolean;
  message: string;
}

export class BorrowTable {
  private static instance: BorrowTable
  
  private constructor() {}

  public static getInstance(): BorrowTable {
    if (!BorrowTable.instance) {
      BorrowTable.instance = new BorrowTable()
    }
    return BorrowTable.instance
  }

  //书架
  public async borrowBook(userId: number, bookIndex: number): Promise<GeneratedTypeLiteralInterface_1> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      // 检查是否已经加入了这本书且还未删除
      const activeBorrow = await this.getActiveBorrow(userId, bookIndex)
      if (activeBorrow) {
        return { success: false, message: '您已经加入了这本书' }
      }

      // 插入加入记录
      const valueBucket: relationalStore.ValuesBucket = {
        user_id: userId,
        book_index: bookIndex,
        status: 1 // 已加入
      }

      const rowId = await store.insert('borrows', valueBucket)
      
      if (rowId > 0) {
        return { success: true, message: '加入成功' }
      } else {
        return { success: false, message: '加入失败' }
      }
    } catch (error) {
      console.error('加入失败:', error)
      return { success: false, message: '加入失败，请重试' }
    }
  }

  // 删除
  public async returnBook(userId: number, bookIndex: number): Promise<GeneratedTypeLiteralInterface_2> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      // 查找记录
      const activeBorrow = await this.getActiveBorrow(userId, bookIndex)
      if (!activeBorrow) {
        return { success: false, message: '没有找到相关的记录' }
      }

      // 更新书架记录为已删除
      const valueBucket: relationalStore.ValuesBucket = {
        //return_date: Math.floor(Date.now() / 1000), // 当前时间戳
        status: 0 // 已删除
      }

      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('id', activeBorrow.id!)

      const rowsAffected = await store.update(valueBucket, predicates)
      
      if (rowsAffected > 0) {
        return { success: true, message: '删除成功' }
      } else {
        return { success: false, message: '删除失败' }
      }
    } catch (error) {
      console.error('删除失败:', error)
      return { success: false, message: '删除失败，请重试' }
    }
  }

  // 检查用户是否已加入某本书
  public async isBorrowed(userId: number, bookIndex: number): Promise<boolean> {
    try {
      const activeBorrow = await this.getActiveBorrow(userId, bookIndex)
      return activeBorrow !== null
    } catch (error) {
      console.error('检查加入状态失败:', error)
      return false
    }
  }

  // 获取用户某本书的活跃记录
  public async getActiveBorrow(userId: number, bookIndex: number): Promise<BorrowRecord | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()

      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('book_index', bookIndex)
      predicates.equalTo('status', 1) // 已加入状态

      const resultSet = await store.query(predicates)

      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        const borrowRecord: BorrowRecord = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          user_id: resultSet.getLong(resultSet.getColumnIndex('user_id')),
          book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
          borrow_date: resultSet.getLong(resultSet.getColumnIndex('borrow_date')),
          return_date: resultSet.isColumnNull(resultSet.getColumnIndex('return_date')) ?
                       undefined : resultSet.getLong(resultSet.getColumnIndex('return_date')),
          status: resultSet.getLong(resultSet.getColumnIndex('status'))
        }
        resultSet.close()
        return borrowRecord
      } else {
        resultSet.close()
        return null
      }
    } catch (error) {
      console.error('获取记录失败:', error)
      return null
    }
  }

  // 获取用户当前加入的所有书籍
  public async getUserCurrentBorrows(userId: number): Promise<number[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('status', 1)
      predicates.orderByDesc('borrow_date')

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
      console.error('获取用户当前书架失败:', error)
      return []
    }
  }

  // 获取用户当前书架的详细记录
  public async getUserCurrentBorrowsWithDetails(userId: number): Promise<BorrowRecord[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('status', 1)
      predicates.orderByDesc('borrow_date')

      const resultSet = await store.query(predicates)
      
      const borrowRecords: BorrowRecord[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const borrowRecord: BorrowRecord = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            user_id: resultSet.getLong(resultSet.getColumnIndex('user_id')),
            book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
            borrow_date: resultSet.getLong(resultSet.getColumnIndex('borrow_date')),
            return_date: resultSet.isColumnNull(resultSet.getColumnIndex('return_date')) ? 
                         undefined : resultSet.getLong(resultSet.getColumnIndex('return_date')),
            status: resultSet.getLong(resultSet.getColumnIndex('status'))
          }
          borrowRecords.push(borrowRecord)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return borrowRecords
    } catch (error) {
      console.error('获取用户当前书架详情失败:', error)
      return []
    }
  }

  // 获取用户的所有加入历史记录
  public async getUserBorrowHistory(userId: number): Promise<BorrowRecord[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('user_id', userId)
      predicates.orderByDesc('borrow_date')

      const resultSet = await store.query(predicates)
      
      const borrowRecords: BorrowRecord[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const borrowRecord: BorrowRecord = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            user_id: resultSet.getLong(resultSet.getColumnIndex('user_id')),
            book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
            borrow_date: resultSet.getLong(resultSet.getColumnIndex('borrow_date')),
            return_date: resultSet.isColumnNull(resultSet.getColumnIndex('return_date')) ? 
                         undefined : resultSet.getLong(resultSet.getColumnIndex('return_date')),
            status: resultSet.getLong(resultSet.getColumnIndex('status'))
          }
          borrowRecords.push(borrowRecord)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return borrowRecords
    } catch (error) {
      console.error('获取用户书架历史失败:', error)
      return []
    }
  }

  // 获取用户当前加入书架数量
  public async getCurrentBorrowCount(userId: number): Promise<number> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('borrows')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('status', 1)

      const resultSet = await store.query(predicates)
      
      const count = resultSet.rowCount
      resultSet.close()
      
      return count
    } catch (error) {
      console.error('获取数量失败:', error)
      return 0
    }
  }
} 