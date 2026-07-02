import router from '@ohos.router'
import { Book, BookTable } from '../utils/BookTable'
import promptAction from '@ohos.promptAction'
import { UserSession } from '../utils/UserSession'
import { FavoriteTable } from '../utils/FavoriteTable'
import { BorrowTable } from '../utils/BorrowTable'

@Entry
@Component
struct BookDetail {
  @State book: Book | null = null
  @State pageOpacity: number = 0
  @State imageScale: number = 0.8
  @State contentOffset: number = 50
  @State contentOpacity: number = 0
  @State isCollected: boolean = false
  @State isBorrowed: boolean = false
  @State buttonOpacity: number = 0
  @State buttonOffset: number = 30

  aboutToAppear() {
    // 获取传递的图书信息
    interface r {
      book:Book
      bookIndex?: number
    }
    const params = router.getParams() as r
    if (params && params.book) {
      this.book = params.book
      // 如果传递了bookIndex，使用它；否则根据书名查找
      const bookIndex = params.bookIndex !== undefined ? params.bookIndex : this.getBookIndex(params.book)
      this.loadBookStatus(bookIndex)
    }
  }

  // 获取书籍在数组中的索引
  private getBookIndex(book: Book): number {
    return book.book_index
  }

  // 加载书籍的收藏和书架状态
  private async loadBookStatus(bookIndex: number) {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (currentUserId && bookIndex >= 0) {
      try {
        // 检查收藏状态
        const favoriteTable = FavoriteTable.getInstance()
        this.isCollected = await favoriteTable.isFavorited(currentUserId, bookIndex)

        // 检查书架状态
        const borrowTable = BorrowTable.getInstance()
        this.isBorrowed = await borrowTable.isBorrowed(currentUserId, bookIndex)
      } catch (error) {
        console.error('加载书籍状态失败:', error)
      }
    }
  }

  build() {
    if (this.book) {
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

          Text('图书详情')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2C3E50')

          Blank()

          // 占位，保持标题居中
          Blank()
            .width(40)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .opacity(this.pageOpacity)

        // 滚动内容
        Scroll() {
          Column() {
            // 图书封面
            Image(this.book.img)
              .width(200)
              .height(280)
              .borderRadius(16)
              .objectFit(ImageFit.Cover)
              .shadow({
                radius: 20,
                color: '#00000030',
                offsetX: 0,
                offsetY: 8
              })
              .margin({ top: 20, bottom: 30 })
              .scale({ x: this.imageScale, y: this.imageScale })
              .animation({
                duration: 600,
                curve: Curve.EaseOut,
                delay: 200
              })
              .onClick(() => {
                const userSession = UserSession.getInstance()
                if (!userSession.isLoggedIn()) {
                  promptAction.showToast({
                    message: '登录观看精彩内容！',
                    duration: 1500
                  })
                  return
                }
                router.pushUrl({
                  url: 'pages/BookReader',
                  params: { book: this.book }
                })
              })

            // 图书信息卡片
            Column() {
              // 书名
              Text(this.book.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2C3E50')
                .textAlign(TextAlign.Center)
                .width('100%')
                .margin({ bottom: 16 })

              // 作者信息
              Row() {
                Text('作者')
                  .fontSize(14)
                  .fontColor('#7F8C8D')
                  .width(60)

                Text(this.book.zuozhe)
                  .fontSize(16)
                  .fontColor('#34495E')
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
              .alignItems(VerticalAlign.Center)

              Divider()
                .color('#ECF0F1')
                .height(1)

              // 出版社信息
              Row() {
                Text('出版社')
                  .fontSize(14)
                  .fontColor('#7F8C8D')
                  .width(60)

                Text(this.book.chubanshe)
                  .fontSize(16)
                  .fontColor('#34495E')
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ top: 12, bottom: 12 })
              .alignItems(VerticalAlign.Center)

              Divider()
                .color('#ECF0F1')
                .height(1)

              // 简介标题
              Text('内容简介')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2C3E50')
                .width('100%')
                .margin({ top: 20, bottom: 12 })

              // 简介内容
              Text(this.book.jianjie)
                .fontSize(15)
                .fontColor('#34495E')
                .lineHeight(24)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .width('100%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .shadow({
              radius: 16,
              color: '#E8E8E8',
              offsetX: 0,
              offsetY: 6
            })
            .margin({ left: 16, right: 16, bottom: 20 })
            .opacity(this.contentOpacity)
            .translate({ y: this.contentOffset })
            .animation({
              duration: 600,
              curve: Curve.EaseOut,
              delay: 400
            })

            // 操作按钮区域
            Row() {
              // 收藏按钮
              Button() {
                Row() {
                  Image(this.isCollected ? $r('sys.media.ohos_ic_public_ok_filled') : $r('sys.media.ohos_ic_public_ok'))
                    .width(20)
                    .height(20)
                    .fillColor(this.isCollected ? '#E74C3C' : '#95A5A6')
                    .margin({ right: 8 })

                  Text(this.isCollected ? '已收藏' : '收藏')
                    .fontSize(16)
                    .fontColor(this.isCollected ? '#E74C3C' : '#34495E')
                    .fontWeight(FontWeight.Medium)
                }
              }
              .width('45%')
              .height(48)
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .border({
                width: 2,
                color: this.isCollected ? '#E74C3C' : '#E9ECEF',
                style: BorderStyle.Solid
              })
              .shadow({
                radius: 8,
                color: this.isCollected ? '#E74C3C30' : '#E8E8E8',
                offsetX: 0,
                offsetY: 3
              })
              .onClick(() => {
                this.handleCollect()
              })
              .animation({
                duration: 200,
                curve: Curve.EaseInOut
              })

              Blank()

              // 加入书架按钮
              Button() {
                Text(this.isBorrowed ? '已在书架' : '加入书架')
                  .fontSize(16)
                  .fontColor(this.isBorrowed ? '#95A5A6' : '#FFFFFF')
                  .fontWeight(FontWeight.Medium)
              }
              .width('45%')
              .height(48)
              .backgroundColor(this.isBorrowed ? '#ECF0F1' : '#3498DB')
              .borderRadius(12)
              .enabled(!this.isBorrowed)
              .shadow({
                radius: this.isBorrowed ? 4 : 10,
                color: this.isBorrowed ? '#BDC3C7' : '#3498DB40',
                offsetX: 0,
                offsetY: this.isBorrowed ? 2 : 4
              })
              .onClick(() => {
                if (!this.isBorrowed) {
                  this.showBorrowDialog()
                }
              })
              .animation({
                duration: 300,
                curve: Curve.EaseInOut
              })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 20, bottom: 20 })
            .opacity(this.buttonOpacity)
            .translate({ y: this.buttonOffset })
            .animation({
              duration: 500,
              curve: Curve.EaseOut,
              delay: 600
            })

            // 底部安全区域
            Blank()
              .height(20)
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FA')
      .onAppear(() => {
        // 页面进入动画
        animateTo({ duration: 400, curve: Curve.EaseOut, delay: 100 }, () => {
          this.pageOpacity = 1
        })

        animateTo({ duration: 600, curve: Curve.EaseOut, delay: 200 }, () => {
          this.imageScale = 1.0
        })

        animateTo({ duration: 600, curve: Curve.EaseOut, delay: 400 }, () => {
          this.contentOpacity = 1
          this.contentOffset = 0
        })

        animateTo({ duration: 500, curve: Curve.EaseOut, delay: 600 }, () => {
          this.buttonOpacity = 1
          this.buttonOffset = 0
        })
      })
    } else {
      // 错误状态
      Column() {
        Text('图书信息加载失败')
          .fontSize(18)
          .fontColor('#E74C3C')

        Button('返回')
          .onClick(() => {
            router.back()
          })
          .margin({ top: 20 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F5F7FA')
    }
  }

  // 处理收藏功能
  async handleCollect() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (!currentUserId) {
      promptAction.showToast({
        message: '请先登录',
        duration: 1500
      })
      return
    }

    const bookIndex = this.getBookIndex(this.book!)
    if (bookIndex < 0) {
      promptAction.showToast({
        message: '书籍信息错误',
        duration: 1500
      })
      return
    }

    try {
      const favoriteTable = FavoriteTable.getInstance()
      const result = await favoriteTable.toggleFavorite(currentUserId, bookIndex)

      if (result.success) {
        animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
          this.isCollected = result.isFavorited
        })

        promptAction.showToast({
          message: result.message,
          duration: 1500
        })
      } else {
        promptAction.showToast({
          message: result.message,
          duration: 1500
        })
      }
    } catch (error) {
      console.error('收藏操作失败:', error)
      promptAction.showToast({
        message: '操作失败，请重试',
        duration: 1500
      })
    }
  }

  // 显示加入确认对话框
  showBorrowDialog() {
    promptAction.showDialog({
      title: '加入书架',
      message: `将《${this.book?.name}》加入书架`,
      buttons: [
        {
          text: '取消',
          color: '#95A5A6'
        },
        {
          text: '确定',
          color: '#3498DB'
        }
      ]
    }).then((result) => {
      if (result.index === 1) { // 点击了确定
        this.handleBorrow()
      }
    })
  }

  // 处理加入功能
  async handleBorrow() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (!currentUserId) {
      promptAction.showToast({
        message: '请先登录',
        duration: 2000
      })
      return
    }

    const bookIndex = this.getBookIndex(this.book!)
    if (bookIndex < 0) {
      promptAction.showToast({
        message: '书籍信息错误',
        duration: 2000
      })
      return
    }

    try {
      const borrowTable = BorrowTable.getInstance()
      const result = await borrowTable.borrowBook(currentUserId, bookIndex)

      if (result.success) {
        animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
          this.isBorrowed = true
        })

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
      console.error('加入操作失败:', error)
      promptAction.showToast({
        message: '加入书架失败，请重试',
        duration: 2000
      })
    }
  }
}