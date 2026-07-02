import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { UserSession } from '../utils/UserSession'

@Component
export default struct Wode {
  @Prop @Watch('onRefreshKeyChange') refreshKey: number = 0
  @State isRefreshing: boolean = false
  @State userCardOpacity: number = 0
  @State userCardOffset: number = -30
  @State menuOpacity: number = 0
  @State menuOffset: number = 20
  @State userName: string = '用户'
  @State userRegisteredDate: string = ''
  @State userSignature: string = ''
  @State userAvatar: string = ''

  aboutToAppear() {
    this.loadUserInfo()
  }

  onRefreshKeyChange() {
    this.loadUserInfo()
  }

  // 处理下拉刷新
  onRefreshing() {
    this.isRefreshing = true
    this.loadUserInfo()
    setTimeout(() => {
      this.isRefreshing = false
      promptAction.showToast({
        message: '刷新成功',
        duration: 1500
      })
    }, 500)
  }

  // 加载用户信息
  private loadUserInfo() {
    const userSession = UserSession.getInstance()
    const currentUser = userSession.getCurrentUser()

    if (currentUser) {
      this.userName = currentUser.username
      if (currentUser.created_at) {
        const date = new Date(currentUser.created_at * 1000)
        this.userRegisteredDate = date.toLocaleDateString('zh-CN')
      } else {
        this.userRegisteredDate = '未知'
      }
      this.userSignature = currentUser.signature || '这个人很懒，什么都没写~'
      this.userAvatar = currentUser.avatar || ''
    } else {
      this.userName = '未登录'
      this.userRegisteredDate = ''
      this.userSignature = ''
      this.userAvatar = ''
    }
  }

  // 获取当前日期
  getCurrentDate(): string {
    const date = new Date()
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    return `${year}-${month}-${day}`
  }

  build() {
    Refresh({ refreshing: $$this.isRefreshing }) {
      Scroll() {
        Column() {
          // 页面标题
          Text('个人中心')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C3E50')
            .margin({ top: 0, bottom: 30 })
            .opacity(this.userCardOpacity)
            .translate({ y: this.userCardOffset })

          // 用户信息卡片
          Column() {
            // 头像区域
            if (this.userAvatar) {
              Image(this.userAvatar)
                .width(80)
                .height(80)
                .borderRadius(40)
                .objectFit(ImageFit.Cover)
                .margin({ bottom: 16 })
            } else {
              Image($r('app.media.head'))
                .width(80)
                .height(80)
                .fillColor('#3498DB')
                .backgroundColor('#EBF3FD')
                .borderRadius(40)
                .padding(20)
                .margin({ bottom: 16 })
            }

            // 用户名
            Text(this.userName)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2C3E50')
              .margin({ bottom: 8 })

            // 注册时间
            if (this.userRegisteredDate) {
              Text(`注册时间：${this.userRegisteredDate}`)
                .fontSize(14)
                .fontColor('#7F8C8D')
                .opacity(0.8)
            }

            // 个性签名
            if (this.userSignature) {
              Text(this.userSignature)
                .fontSize(14)
                .fontColor('#95A5A6')
                .fontStyle(FontStyle.Italic)
                .margin({ top: 12 })
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }
          .width('100%')
          .padding(32)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .shadow({
            radius: 16,
            color: '#E8E8E8',
            offsetX: 0,
            offsetY: 6
          })
          .margin({ left: 16, right: 16, bottom: 30 })
          .alignItems(HorizontalAlign.Center)
          .opacity(this.userCardOpacity)
          .translate({ y: this.userCardOffset })
          .animation({
            duration: 600,
            curve: Curve.EaseOut,
            delay: 200
          })
          .onClick(() => {
            const userSession = UserSession.getInstance()
            if (!userSession.isLoggedIn()) {
              router.pushUrl({
                url: 'pages/Login'
              })
            } else {
              promptAction.showToast({
                message: '已登录',
                duration: 1500
              })
            }
          })

          // 功能菜单列表
          Column({ space: 16 }) {
            // 编辑信息
            this.MenuItemCard(
              $r('sys.media.ohos_ic_public_edit'),
              '编辑信息',
              '修改头像、昵称和签名',
              '#3498DB',
              () => {
                this.navigateToEditProfile()
              }
            )
            
            // 我的收藏
            this.MenuItemCard(
              $r('sys.media.ohos_ic_public_ok'),
              '我的收藏',
              '查看已收藏的图书',
              '#E74C3C',
              () => {
                this.navigateToCollections()
              }
            )

            // 修改密码
            this.MenuItemCard(
              $r('app.media.password'),
              '修改密码',
              '更改登录密码',
              '#F39C12',
              () => {
                this.navigateToChangePassword()
              }
            )

            // 退出登录
            this.MenuItemCard(
              $r('app.media.exit'),
              '退出登录',
              '安全退出当前账户',
              '#95A5A6',
              () => {
                this.showLogoutDialog()
              }
            )
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .opacity(this.menuOpacity)
          .translate({ y: this.menuOffset })
          .animation({
            duration: 600,
            curve: Curve.EaseOut,
            delay: 400
          })

          // 底部安全区域
          Blank()
            .height(80) // 为底部Tab预留空间
        }
        .width('100%')
        .backgroundColor('#F5F7FA')
        .padding({ top: 40, bottom: 20 })
        .onAppear(() => {
          // 页面进入动画
          animateTo({ duration: 600, curve: Curve.EaseOut, delay: 100 }, () => {
            this.userCardOpacity = 1
            this.userCardOffset = 0
          })

          animateTo({ duration: 600, curve: Curve.EaseOut, delay: 300 }, () => {
            this.menuOpacity = 1
            this.menuOffset = 0
          })
        })
      }
      .width('100%')
      .height('100%')
      .scrollable(ScrollDirection.Vertical)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
    }
    .onRefreshing(() => {
      this.onRefreshing()
    })
  }

  // 菜单项卡片组件
  @Builder MenuItemCard(
    icon: Resource,
    title: string,
    subtitle: string,
    iconColor: string,
    onClickHandler: () => void
  ) {
    Row() {
      // 图标区域
      Row() {
        Image(icon)
          .width(24)
          .height(24)
          .fillColor(iconColor)
      }
      .width(48)
      .height(48)
      .backgroundColor(`${iconColor}20`)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center)
      .margin({ right: 16 })

      // 文字信息
      Column() {
        Text(title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2C3E50')
          .width('100%')
          .margin({ bottom: 4 })

        Text(subtitle)
          .fontSize(14)
          .fontColor('#7F8C8D')
          .width('100%')
          .opacity(0.8)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 右侧箭头
      Image($r('sys.media.ohos_ic_public_arrow_right'))
        .width(16)
        .height(16)
        .fillColor('#BDC3C7')
        .margin({ right: 8 })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: '#E8E8E8',
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      // 点击动画
      animateTo({ duration: 150, curve: Curve.EaseInOut }, () => {
        // 可以添加点击反馈效果
      })
      onClickHandler()
    })
    .gesture(
      TapGesture()
        .onAction(() => {
          // 点击反馈动画
          animateTo({ duration: 100 }, () => {
            // 轻微的点击反馈
          })
        })
    )
  }

  // 导航到收藏页面
  navigateToCollections() {
    const userSession = UserSession.getInstance()
    if (!userSession.isLoggedIn()) {
      promptAction.showToast({
        message: '暂无数据，请先登录！',
        duration: 1500
      })
      return
    }
    router.pushUrl({
      url: 'pages/MyCollections'
    }).catch(() => {
      promptAction.showToast({
        message: '',
        duration: 2000
      })
    })
  }



  // 导航到修改密码页面
  navigateToChangePassword() {
    const userSession = UserSession.getInstance()
    if (!userSession.isLoggedIn()) {
      promptAction.showToast({
        message: '请先登录或注册账号！',
        duration: 1500
      })
      return
    }
    router.pushUrl({
      url: 'pages/ChangePassword'
    }).catch(() => {
      promptAction.showToast({
        message: '',
        duration: 2000
      })
    })
  }

  // 导航到编辑信息页面
  navigateToEditProfile() {
    const userSession = UserSession.getInstance()
    if (!userSession.isLoggedIn()) {
      promptAction.showToast({
        message: '请先登录或注册账号！',
        duration: 1500
      })
      return
    }
    router.pushUrl({
      url: 'pages/EditProfile'
    }).catch(() => {
      promptAction.showToast({
        message: '',
        duration: 2000
      })
    })
  }

  // 显示退出登录确认对话框
  showLogoutDialog() {
    const userSession = UserSession.getInstance()
    if (!userSession.isLoggedIn()) {
      promptAction.showToast({
        message: '请先登录或注册账号！',
        duration: 1500
      })
      return
    }
    promptAction.showDialog({
      title: '退出登录',
      message: '确定要退出当前账户吗？',
      buttons: [
        {
          text: '取消',
          color: '#95A5A6'
        },
        {
          text: '确定',
          color: '#E74C3C'
        }
      ]
    }).then((result) => {
      if (result.index === 1) { // 点击了确定
        this.handleLogout()
      }
    })
  }

  // 处理退出登录
  handleLogout() {
    const userSession = UserSession.getInstance()
    userSession.logout()

    promptAction.showToast({
      message: '退出登录成功',
      duration: 2000
    })

    // 延迟跳转到登录页面
    setTimeout(() => {
      router.replaceUrl({
        url: 'pages/Index'
      })
    }, 1000)
  }
}
