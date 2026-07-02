import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface CheckIn {
  id?: number
  user_id: number
  check_in_date: string
  created_at?: number
}

export interface CheckInResult {
  success: boolean
  message: string
  consecutiveDays?: number
}

export class CheckInTable {
  private static instance: CheckInTable

  private constructor() {}

  public static getInstance(): CheckInTable {
    if (!CheckInTable.instance) {
      CheckInTable.instance = new CheckInTable()
    }
    return CheckInTable.instance
  }

  private getTodayDate(): string {
    const now = new Date()
    const year = now.getFullYear()
    const month = String(now.getMonth() + 1).padStart(2, '0')
    const day = String(now.getDate()).padStart(2, '0')
    return `${year}-${month}-${day}`
  }

  public async checkIn(userId: number): Promise<CheckInResult> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      const today = this.getTodayDate()

      const valueBucket: relationalStore.ValuesBucket = {
        user_id: userId,
        check_in_date: today
      }

      const rowId = await store.insert('check_ins', valueBucket)

      const consecutiveDays = await this.getConsecutiveDays(userId)

      const result: CheckInResult = {
        success: true,
        message: '签到成功！',
        consecutiveDays: consecutiveDays
      }
      return result
    } catch (error) {
      console.error('签到失败:', error)
      const result: CheckInResult = {
        success: false,
        message: '今天已经签到过了'
      }
      return result
    }
  }

  public async hasCheckedInToday(userId: number): Promise<boolean> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      const today = this.getTodayDate()

      const predicates = new relationalStore.RdbPredicates('check_ins')
      predicates.equalTo('user_id', userId)
      predicates.equalTo('check_in_date', today)

      const resultSet = await store.query(predicates)
      const hasCheckedIn = resultSet.rowCount > 0
      resultSet.close()

      return hasCheckedIn
    } catch (error) {
      console.error('检查今日签到状态失败:', error)
      return false
    }
  }

  public async getCheckInHistory(userId: number, limit: number = 30): Promise<CheckIn[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()

      const predicates = new relationalStore.RdbPredicates('check_ins')
      predicates.equalTo('user_id', userId)
      predicates.orderByDesc('check_in_date')
      predicates.limitAs(limit)

      const resultSet = await store.query(predicates)

      const checkIns: CheckIn[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const checkIn: CheckIn = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            user_id: resultSet.getLong(resultSet.getColumnIndex('user_id')),
            check_in_date: resultSet.getString(resultSet.getColumnIndex('check_in_date')),
            created_at: resultSet.getLong(resultSet.getColumnIndex('created_at'))
          }
          checkIns.push(checkIn)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()

      return checkIns
    } catch (error) {
      console.error('获取签到历史失败:', error)
      return []
    }
  }

  public async getConsecutiveDays(userId: number): Promise<number> {
    try {
      const checkIns = await this.getCheckInHistory(userId, 60)
      if (checkIns.length === 0) {
        return 0
      }

      const today = new Date()
      let consecutiveDays = 0
      let currentDate = new Date(today)

      const dateSet = new Set<string>()
      for (const checkIn of checkIns) {
        dateSet.add(checkIn.check_in_date)
      }

      for (let i = 0; i < 365; i++) {
        const year = currentDate.getFullYear()
        const month = String(currentDate.getMonth() + 1).padStart(2, '0')
        const day = String(currentDate.getDate()).padStart(2, '0')
        const dateStr = `${year}-${month}-${day}`

        if (dateSet.has(dateStr)) {
          consecutiveDays++
          currentDate.setDate(currentDate.getDate() - 1)
        } else {
          break
        }
      }

      return consecutiveDays
    } catch (error) {
      console.error('获取连续签到天数失败:', error)
      return 0
    }
  }

  public async getTotalCheckInDays(userId: number): Promise<number> {
    try {
      const store = DatabaseManager.getInstance().getStore()

      const predicates = new relationalStore.RdbPredicates('check_ins')
      predicates.equalTo('user_id', userId)

      const resultSet = await store.query(predicates)
      const totalDays = resultSet.rowCount
      resultSet.close()

      return totalDays
    } catch (error) {
      console.error('获取总签到天数失败:', error)
      return 0
    }
  }
}
