import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { UserTable, User } from '../utils/UserTable'
import { UserSession } from '../utils/UserSession'

@Entry
@Component
struct ChangePassword {
  @State oldPassword: string = ''
  @State newPassword: string = ''
  @State confirmPassword: string = ''
  @State isLoading: boolean = false
  @State cardOpacity: number = 0
  @State cardScale: number = 0.9
  @State titleOpacity: number = 0
  @State titleOffset: number = -30

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('sys.media.ohos_ic_public_arrow_left'))
          .width(40)
          .height(40)
          .fillColor('#2C3E50')
          .onClick(() => {
            router.back()
          })
          .padding(8)
          .borderRadius(20)
          .backgroundColor('#FFFFFF')
          .shadow({
            radius: 6,
            color: '#E8E8E8',
            offsetX: 0,
            offsetY: 2
          })

        Blank()

        Text('修改密码')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2C3E50')

        Blank()

        Blank()
          .width(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .opacity(this.titleOpacity)
      .translate({ y: this.titleOffset })

      // 提示信息
      Text('为了您的账户安全，请输入原密码并设置新密码')
        .fontSize(14)
        .fontColor('#7F8C8D')
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 20, bottom: 30 })
        .opacity(this.titleOpacity)
        .translate({ y: this.titleOffset })

      // 修改密码表单卡片
      Column() {
        // 原密码输入框
        Column() {
          Text('原密码')
            .fontSize(14)
            .fontColor('#34495E')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入原密码' })
            .width('100%')
            .height(48)
            .backgroundColor('#F8F9FA')
            .borderRadius(12)
            .border({ width: 1, color: '#E9ECEF', style: BorderStyle.Solid })
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .placeholderColor('#95A5A6')
            .type(InputType.Password)
            .onChange((value: string) => {
              this.oldPassword = value
            })
            .focusOnTouch(true)
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 24 })

        // 新密码输入框
        Column() {
          Text('新密码')
            .fontSize(14)
            .fontColor('#34495E')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入新密码（至少6位）' })
            .width('100%')
            .height(48)
            .backgroundColor('#F8F9FA')
            .borderRadius(12)
            .border({ width: 1, color: '#E9ECEF', style: BorderStyle.Solid })
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .placeholderColor('#95A5A6')
            .type(InputType.Password)
            .onChange((value: string) => {
              this.newPassword = value
            })
            .focusOnTouch(true)
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 24 })

        // 确认新密码输入框
        Column() {
          Text('确认新密码')
            .fontSize(14)
            .fontColor('#34495E')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请再次输入新密码' })
            .width('100%')
            .height(48)
            .backgroundColor('#F8F9FA')
            .borderRadius(12)
            .border({ 
              width: 1, 
              color: this.confirmPassword.length > 0 && this.newPassword !== this.confirmPassword ? '#E74C3C' : '#E9ECEF', 
              style: BorderStyle.Solid 
            })
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .placeholderColor('#95A5A6')
            .type(InputType.Password)
            .onChange((value: string) => {
              this.confirmPassword = value
            })
            .focusOnTouch(true)
          
          // 密码不匹配提示
          if (this.confirmPassword.length > 0 && this.newPassword !== this.confirmPassword) {
            Text('两次输入的密码不一致')
              .fontSize(12)
              .fontColor('#E74C3C')
              .width('100%')
              .margin({ top: 4 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 32 })

        // 确认修改按钮
        Button(this.isLoading ? '修改中...' : '确认修改')
          .width('100%')
          .height(48)
          .backgroundColor('#3498DB')
          .borderRadius(12)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .enabled(!this.isLoading && this.canSubmit())
          .opacity((!this.isLoading && this.canSubmit()) ? 1.0 : 0.6)
          .shadow({
            radius: 8,
            color: '#3498DB',
            offsetX: 0,
            offsetY: 4
          })
          .onClick(() => {
            this.handleChangePassword()
          })
      }
      .width('90%')
      .padding(32)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .shadow({
        radius: 20,
        color: '#E8E8E8',
        offsetX: 0,
        offsetY: 8
      })
      .margin({ left: 24, right: 24 })
      .opacity(this.cardOpacity)
      .scale({ x: this.cardScale, y: this.cardScale })
      .animation({
        duration: 600,
        curve: Curve.EaseOut,
        delay: 300
      })

      Blank()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .padding({ top: 40, bottom: 40 })
    .justifyContent(FlexAlign.Start)
    .onAppear(() => {
      // 页面进入动画
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 100 }, () => {
        this.titleOpacity = 1
        this.titleOffset = 0
      })
      
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 300 }, () => {
        this.cardOpacity = 1
        this.cardScale = 1.0
      })
    })
  }

  // 检查是否可以提交
  canSubmit(): boolean {
    return this.oldPassword.length > 0 && 
           this.newPassword.length >= 6 && 
           this.confirmPassword.length > 0 && 
           this.newPassword === this.confirmPassword
  }

  // 处理修改密码
  async handleChangePassword() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()
    
    if (!currentUserId) {
      promptAction.showToast({
        message: '请先登录',
        duration: 2000
      })
      return
    }

    if (this.newPassword.length < 6) {
      promptAction.showToast({
        message: '新密码长度至少6位',
        duration: 2000
      })
      return
    }

    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({
        message: '两次输入的密码不一致',
        duration: 2000
      })
      return
    }

    this.isLoading = true

    try {
      const userTable = UserTable.getInstance()
      const result = await userTable.changePassword(currentUserId, this.oldPassword.trim(), this.newPassword.trim())
      
      this.isLoading = false
      
      if (result.success) {
        // 更新当前用户的密码信息
        const currentUser = userSession.getCurrentUser()
        if (currentUser) {
          const updatedUser: User = {
            id: currentUser.id,
            username: currentUser.username,
            password: this.newPassword.trim(),
            created_at: currentUser.created_at
          }
          userSession.updateCurrentUser(updatedUser)
        }
        
        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
        
        // 延迟返回
        setTimeout(() => {
          router.back()
        }, 1000)
      } else {
        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
      }
    } catch (error) {
      this.isLoading = false
      promptAction.showToast({
        message: '修改密码失败，请重试',
        duration: 2000
      })
      console.error('修改密码失败:', error)
    }
  }
} 