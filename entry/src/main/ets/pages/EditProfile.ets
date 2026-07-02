import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import picker from '@ohos.file.picker'
import { UserTable, User } from '../utils/UserTable'
import { UserSession } from '../utils/UserSession'

@Entry
@Component
struct EditProfile {
  @State username: string = ''
  @State signature: string = ''
  @State avatar: string = ''
  @State isLoading: boolean = false
  @State cardOpacity: number = 0
  @State cardScale: number = 0.9
  @State titleOpacity: number = 0
  @State titleOffset: number = -30

  aboutToAppear() {
    this.loadUserInfo()
  }

  // 加载用户信息
  private loadUserInfo() {
    const userSession = UserSession.getInstance()
    const currentUser = userSession.getCurrentUser()

    if (currentUser) {
      this.username = currentUser.username
      this.signature = currentUser.signature || ''
      this.avatar = currentUser.avatar || ''
    }
  }

  // 选择头像
  async selectAvatar() {
    try {
      const photoPicker = new picker.PhotoViewPicker()
      const result = await photoPicker.select({
        MIMEType: picker.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      })

      if (result.photoUris && result.photoUris.length > 0) {
        this.avatar = result.photoUris[0]
        promptAction.showToast({
          message: '头像选择成功',
          duration: 1500
        })
      }
    } catch (error) {
      console.error('选择头像失败:', error)
      promptAction.showToast({
        message: '选择头像失败，请重试',
        duration: 2000
      })
    }
  }

  // 检查是否可以提交
  canSubmit(): boolean {
    return this.username.trim().length > 0
  }

  // 处理保存个人信息
  async handleSaveProfile() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (!currentUserId) {
      promptAction.showToast({
        message: '请先登录',
        duration: 2000
      })
      return
    }

    if (this.username.trim().length === 0) {
      promptAction.showToast({
        message: '昵称不能为空',
        duration: 2000
      })
      return
    }

    this.isLoading = true

    try {
      const userTable = UserTable.getInstance()
      const result = await userTable.updateUserInfo(
        currentUserId,
        this.username.trim(),
        this.signature.trim(),
        this.avatar
      )

      this.isLoading = false

      if (result.success && result.user) {
        userSession.updateCurrentUser(result.user)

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
        message: '保存失败，请重试',
        duration: 2000
      })
      console.error('保存个人信息失败:', error)
    }
  }

  build() {
    Scroll() {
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

          Text('编辑信息')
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
        Text('修改您的头像、昵称和个性签名')
          .fontSize(14)
          .fontColor('#7F8C8D')
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 20, bottom: 30 })
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })

        // 编辑信息表单卡片
        Column() {
          // 头像区域
          Column() {
            Text('头像')
              .fontSize(14)
              .fontColor('#34495E')
              .fontWeight(FontWeight.Medium)
              .width('100%')
              .margin({ bottom: 16 })

            // 头像显示
            Row() {
              if (this.avatar) {
                Image(this.avatar)
                  .width(80)
                  .height(80)
                  .borderRadius(40)
                  .objectFit(ImageFit.Cover)
              } else {
                Image($r('app.media.head'))
                  .width(80)
                  .height(80)
                  .fillColor('#3498DB')
                  .backgroundColor('#EBF3FD')
                  .borderRadius(40)
                  .padding(20)
              }

              Column() {
                Text('点击更换头像')
                  .fontSize(14)
                  .fontColor('#3498DB')
                  .fontWeight(FontWeight.Medium)

                Text('从相册选择图片')
                  .fontSize(12)
                  .fontColor('#95A5A6')
                  .margin({ top: 4 })
              }
              .margin({ left: 16 })
              .alignItems(HorizontalAlign.Start)

              Blank()
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F8F9FA')
            .borderRadius(12)
            .border({ width: 1, color: '#E9ECEF', style: BorderStyle.Solid })
            .onClick(() => {
              this.selectAvatar()
            })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ bottom: 24 })

          // 用户名输入框
          Column() {
            Text('昵称')
              .fontSize(14)
              .fontColor('#34495E')
              .fontWeight(FontWeight.Medium)
              .width('100%')
              .margin({ bottom: 8 })

            TextInput({ text: this.username, placeholder: '请输入昵称' })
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
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ bottom: 24 })

          // 个性签名输入框
          Column() {
            Text('个性签名')
              .fontSize(14)
              .fontColor('#34495E')
              .fontWeight(FontWeight.Medium)
              .width('100%')
              .margin({ bottom: 8 })

            TextArea({ text: this.signature, placeholder: '请输入个性签名' })
              .width('100%')
              .height(120)
              .backgroundColor('#F8F9FA')
              .borderRadius(12)
              .border({ width: 1, color: '#E9ECEF', style: BorderStyle.Solid })
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .fontSize(16)
              .placeholderColor('#95A5A6')
              .onChange((value: string) => {
                this.signature = value
              })
              .focusOnTouch(true)
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ bottom: 32 })

          // 保存按钮
          Button(this.isLoading ? '保存中...' : '保存')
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
              this.handleSaveProfile()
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
    .scrollBar(BarState.Off)
    .scrollable(ScrollDirection.Vertical)
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .padding({ top: 40, bottom: 40 })
  }
}
