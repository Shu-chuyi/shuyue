import { CheckInTable } from '../utils/CheckInTable'
import { UserSession } from '../utils/UserSession'
import promptAction from '@ohos.promptAction'

@Component
export default struct Qiandao {
  @State hasCheckedIn: boolean = false
  @State consecutiveDays: number = 0
  @State totalDays: number = 0
  @State isLoading: boolean = false
  @State cardOpacity: number = 0
  @State titleOpacity: number = 0

  aboutToAppear() {
    this.loadCheckInStatus()
  }

  async loadCheckInStatus() {
    try {
      const userSession = UserSession.getInstance()
      const userId = userSession.getCurrentUserId()

      if (!userId) {
        return
      }

      const checkInTable = CheckInTable.getInstance()
      this.hasCheckedIn = await checkInTable.hasCheckedInToday(userId)
      this.consecutiveDays = await checkInTable.getConsecutiveDays(userId)
      this.totalDays = await checkInTable.getTotalCheckInDays(userId)
    } catch (error) {
      console.error('加载签到状态失败:', error)
    }
  }

  async handleCheckIn() {
    try {
      const userSession = UserSession.getInstance()
      const userId = userSession.getCurrentUserId()

      if (!userId) {
        promptAction.showToast({
          message: '请先登录',
          duration: 2000
        })
        return
      }

      this.isLoading = true

      const checkInTable = CheckInTable.getInstance()
      const result = await checkInTable.checkIn(userId)

      this.isLoading = false

      if (result.success) {
        this.hasCheckedIn = true
        if (result.consecutiveDays !== undefined) {
          this.consecutiveDays = result.consecutiveDays
        }
        this.totalDays++

        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
      } else {
        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
      }
    } catch (error) {
      this.isLoading = false
      console.error('签到失败:', error)
      promptAction.showToast({
        message: '签到失败，请重试',
        duration: 2000
      })
    }
  }

  getWeekDays(): string[] {
    const weekDays = ['日', '一', '二', '三', '四', '五', '六']
    const today = new Date()
    const result: string[] = []

    for (let i = 6; i >= 0; i--) {
      const date = new Date(today)
      date.setDate(date.getDate() - i)
      const dayIndex = date.getDay()
      result.push(weekDays[dayIndex])
    }

    return result
  }

  getDates(): string[] {
    const today = new Date()
    const result: string[] = []

    for (let i = 6; i >= 0; i--) {
      const date = new Date(today)
      date.setDate(date.getDate() - i)
      result.push(String(date.getDate()))
    }

    return result
  }

  build() {
    Scroll() {
      Column() {
        Text('每日签到')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .width('100%')
          .margin({ bottom: 24 })
          .textAlign(TextAlign.Start)
          .padding({ left: 24, right: 24 })
          .opacity(this.titleOpacity)

        Column() {
          Row() {
            Column() {
              Text('连续签到')
                .fontSize(14)
                .fontColor('#7F8C8D')
                .margin({ bottom: 4 })

              Text(`${this.consecutiveDays}天`)
                .fontSize(32)
                .fontWeight(FontWeight.Bold)
                .fontColor('#3498DB')
            }
            .layoutWeight(1)

            Column() {
              Text('累计签到')
                .fontSize(14)
                .fontColor('#7F8C8D')
                .margin({ bottom: 4 })

              Text(`${this.totalDays}天`)
                .fontSize(32)
                .fontWeight(FontWeight.Bold)
                .fontColor('#27AE60')
            }
            .layoutWeight(1)
          }
          .width('100%')
          .padding(24)
        }
        .width('90%')
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .shadow({
          radius: 16,
          color: '#E8E8E8',
          offsetX: 0,
          offsetY: 8
        })
        .margin({ bottom: 24 })
        .opacity(this.cardOpacity)

        Column() {
          Text('本周签到')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2C3E50')
            .width('100%')
            .margin({ bottom: 16 })
            .textAlign(TextAlign.Start)

          Row() {
            ForEach(this.getWeekDays(), (day: string, index: number) => {
              Column() {
                Text(day)
                  .fontSize(12)
                  .fontColor('#95A5A6')
                  .margin({ bottom: 8 })

                Text(this.getDates()[index])
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(index === 6 ? '#3498DB' : '#2C3E50')
              }
              .width(40)
              .height(60)
              .justifyContent(FlexAlign.Center)
              .backgroundColor(index === 6 ? '#EBF3FD' : '#F8F9FA')
              .borderRadius(12)
            }, (day: string, index: number) => `${day}_${index}`)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('90%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(20)
        .shadow({
          radius: 16,
          color: '#E8E8E8',
          offsetX: 0,
          offsetY: 8
        })
        .margin({ bottom: 24 })
        .opacity(this.cardOpacity)

        Button(this.isLoading ? '签到中...' : (this.hasCheckedIn ? '今日已签到' : '立即签到'))
          .width('90%')
          .height(56)
          .backgroundColor(this.hasCheckedIn ? '#BDC3C7' : '#3498DB')
          .borderRadius(16)
          .fontSize(18)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .enabled(!this.isLoading && !this.hasCheckedIn)
          .opacity((!this.isLoading && !this.hasCheckedIn) ? 1.0 : 0.6)
          .shadow({
            radius: 12,
            color: this.hasCheckedIn ? '#BDC3C740' : '#3498DB40',
            offsetX: 0,
            offsetY: 4
          })
          .onClick(() => {
            this.handleCheckIn()
          })
          .opacity(this.cardOpacity)

        Text(this.hasCheckedIn ? '书中自有颜如玉！' : '今天你读书了吗？')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.hasCheckedIn ? '#FFA726' : '#3498DB')
          .fontStyle(FontStyle.Italic)
          .margin({ top: 32 })
          .opacity(this.cardOpacity)
          .shadow({
            radius: 6,
            color: this.hasCheckedIn ? '#E74C3C40' : '#3498DB40',
            offsetX: 3,
            offsetY: 3
          })
          .letterSpacing(3)

        Blank()
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ top: 40, bottom: 40 })
      .justifyContent(FlexAlign.Start)
    }
    .scrollBar(BarState.Off)
    .scrollable(ScrollDirection.Vertical)
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .onAppear(() => {
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 100 }, () => {
        this.titleOpacity = 1
      })
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 300 }, () => {
        this.cardOpacity = 1
      })
    })
  }
}
