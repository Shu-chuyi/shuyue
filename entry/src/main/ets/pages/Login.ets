import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { UserTable } from '../utils/UserTable'
import { UserSession } from '../utils/UserSession'

@Entry
@Component
struct Login {
  @State username: string = ''
  @State password: string = ''
  @State isLoading: boolean = false
  @State cardScale: number = 0.8
  @State cardOpacity: number = 0
  @State titleOffset: number = -50
  @State titleOpacity: number = 0
  @State inputFocused: boolean = false

  build() {
    Column() {
      // 顶部标题区域
      Column() {
        Text('欢迎回来')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .margin({ top: 60, bottom: 8 })
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })
        
        Text('请登录您的账户')
          .fontSize(16)
          .fontColor('#7F8C8D')
          .opacity(this.titleOpacity * 0.8)
          .translate({ y: this.titleOffset })
      }
      .alignItems(HorizontalAlign.Center)
      .margin({ bottom: 60 })
      .animation({
        duration: 800,
        curve: Curve.EaseOut,
        delay: 200
      })

      // 登录卡片
      Column() {
        // 账号输入框
        Column() {
          Text('账号')
            .fontSize(14)
            .fontColor('#34495E')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入账号' })
            .width('100%')
            .height(48)
            .backgroundColor('#F8F9FA')
            .borderRadius(12)
            .border({ width: 1, color: '#E9ECEF', style: BorderStyle.Solid })
            .padding({ left: 16, right: 16 })
            .fontSize(16)
            .placeholderColor('#95A5A6')
            .onChange((value: string) => {
              this.username = value
            })
            .focusOnTouch(true)
            .onFocus(() => {
              animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
                this.inputFocused = true
              })
            })
            .onBlur(() => {
              animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
                this.inputFocused = false
              })
            })
            .scale({ x: this.inputFocused ? 1.02 : 1.0 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 24 })

        // 密码输入框
        Column() {
          Text('密码')
            .fontSize(14)
            .fontColor('#34495E')
            .fontWeight(FontWeight.Medium)
            .width('100%')
            .margin({ bottom: 8 })
          
          TextInput({ placeholder: '请输入密码' })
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
              this.password = value
            })
            .focusOnTouch(true)
            .onFocus(() => {
              animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
                this.inputFocused = true
              })
            })
            .onBlur(() => {
              animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
                this.inputFocused = false
              })
            })
            .scale({ x: this.inputFocused ? 1.02 : 1.0 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 32 })

        // 登录按钮
        Button(this.isLoading ? '登录中...' : '登录')
          .width('100%')
          .height(48)
          .backgroundColor('#3498DB')
          .borderRadius(12)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .enabled(!this.isLoading && this.username.length > 0 && this.password.length > 0)
          .opacity((!this.isLoading && this.username.length > 0 && this.password.length > 0) ? 1.0 : 0.6)
          .shadow({
            radius: 8,
            color: '#3498DB',
            offsetX: 0,
            offsetY: 4
          })
          .onClick(() => {
            this.handleLogin()
          })
          .margin({ bottom: 24 })

        // 注册链接
        Row() {
          Text('还没有账户？')
            .fontSize(14)
            .fontColor('#7F8C8D')
          
          Text('立即注册')
            .fontSize(14)
            .fontColor('#3498DB')
            .fontWeight(FontWeight.Medium)
            .onClick(() => {
              router.pushUrl({
                url: 'pages/Register'
              })
            })
        }
        .justifyContent(FlexAlign.Center)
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
      .scale({ x: this.cardScale, y: this.cardScale })
      .opacity(this.cardOpacity)
      .animation({
        duration: 600,
        curve: Curve.EaseOut,
        delay: 400
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .padding({ top: 0, bottom: 40 })
    .justifyContent(FlexAlign.Center)
    .onAppear(() => {
      // 页面进入动画
      animateTo({ duration: 800, curve:  Curve.EaseOut, delay: 100 }, () => {
        this.titleOpacity = 1
        this.titleOffset = 0
      })

      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 300 }, () => {
        this.cardScale = 1.0
        this.cardOpacity = 1
      })
    })
  }

  // 处理登录逻辑
  async handleLogin() {
    if (this.username.trim() === '' || this.password.trim() === '') {
      promptAction.showToast({
        message: '请输入账号和密码',
        duration: 2000
      })
      return
    }

    this.isLoading = true

    try {
      const userTable = UserTable.getInstance()
      const result = await userTable.login(this.username.trim(), this.password.trim())
      
      this.isLoading = false
      
      if (result.success && result.user) {
        // 保存用户信息到会话
        UserSession.getInstance().setCurrentUser(result.user)
        
        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
        
        // 跳转到首页
        setTimeout(() => {
          router.replaceUrl({
            url: 'pages/Index'
          })
        }, 500)
      } else {
        promptAction.showToast({
          message: result.message,
          duration: 2000
        })
      }
    } catch (error) {
      this.isLoading = false
      promptAction.showToast({
        message: '登录失败，请重试',
        duration: 2000
      })
      console.error('登录失败:', error)
    }
  }

} 