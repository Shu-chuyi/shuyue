import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { Book, BookTable } from '../utils/BookTable'
import { UserSession } from '../utils/UserSession'
import { FavoriteTable } from '../utils/FavoriteTable'

@Entry
@Component
struct MyCollections {
  @State collectedBooks: Book[] = []
  @State titleOpacity: number = 0
  @State titleOffset: number = -30
  @State listOpacity: number = 0

  aboutToAppear() {
    this.loadUserCollections()
  }

  // 加载用户收藏的图书
  private async loadUserCollections() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()
    
    if (!currentUserId) {
      console.warn('用户未登录，无法加载收藏')
      return
    }

    try {
      const favoriteTable = FavoriteTable.getInstance()
      const bookTable = BookTable.getInstance()
      const favoriteIndexes = await favoriteTable.getUserFavorites(currentUserId)
      
      // 根据索引获取对应的书籍信息
      const collectedBooks: Book[] = []
      for (const index of favoriteIndexes) {
        if (index >= 0) {
          const book = await bookTable.getBookByIndex(index)
          if (book) {
            collectedBooks.push(book)
          }
        }
      }
      this.collectedBooks = collectedBooks
    } catch (error) {
      console.error('加载用户收藏失败:', error)
      this.collectedBooks = []
    }
  }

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

        Text('我的收藏')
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

      if (this.collectedBooks.length > 0) {
        // 收藏统计
        Text(`共收藏 ${this.collectedBooks.length} 本图书`)
          .fontSize(14)
          .fontColor('#7F8C8D')
          .margin({ top: 16, bottom: 20 })
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })

        // 收藏图书列表
        List({ space: 16 }) {
          ForEach(this.collectedBooks, (book: Book, index: number) => {
            ListItem() {
              this.CollectionCard(book, index)
            }
            .onClick(() => {
              // 跳转到图书详情页
              const bookIndex = book.book_index
              router.pushUrl({
                url: 'pages/BookDetail',
                params: {
                  book: book,
                  bookIndex: bookIndex
                }
              })
            })
          }, (book: Book, index: number) => `${book.name}_${index}`)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16 })
        .scrollBar(BarState.Off)
        .opacity(this.listOpacity)
        .animation({
          duration: 600,
          curve: Curve.EaseOut,
          delay: 400
        })
      } else {
        // 空状态页面
        Column() {
          Image($r('sys.media.ohos_ic_public_close'))
            .width(80)
            .height(80)
            .fillColor('#BDC3C7')
            .margin({ bottom: 20 })

          Text('暂无收藏')
            .fontSize(18)
            .fontColor('#7F8C8D')
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 8 })

          Text('去书城看看有什么好书吧')
            .fontSize(14)
            .fontColor('#95A5A6')
            .margin({ bottom: 30 })

          Button('去逛逛')
            .width(120)
            .height(40)
            .backgroundColor('#3498DB')
            .borderRadius(20)
            .fontSize(14)
            .fontColor('#FFFFFF')
            .onClick(() => {
              router.replaceUrl({ url: 'pages/Index' })
            })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .opacity(this.listOpacity)
      }

      // 底部安全区域
      Blank()
        .height(20)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .padding({ top: 40, bottom: 0 })
    .onAppear(() => {
      // 页面进入动画
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 100 }, () => {
        this.titleOpacity = 1
        this.titleOffset = 0
      })
      
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 300 }, () => {
        this.listOpacity = 1
      })
    })
  }

  // 收藏图书卡片组件
  @Builder CollectionCard(book: Book, index: number) {
    Row() {
      // 图书封面
      Image(book.img)
        .width(80)
        .height(110)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .shadow({
          radius: 8,
          color: '#00000020',
          offsetX: 2,
          offsetY: 4
        })

      // 图书信息
      Column() {
        Text(book.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ bottom: 6 })

        Text(`作者：${book.zuozhe}`)
          .fontSize(14)
          .fontColor('#7F8C8D')
          .width('100%')
          .margin({ bottom: 4 })

        Text(`出版社：${book.chubanshe}`)
          .fontSize(12)
          .fontColor('#95A5A6')
          .width('100%')
          .margin({ bottom: 8 })

        Text(book.jianjie)
          .fontSize(13)
          .fontColor('#34495E')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .lineHeight(18)
          .opacity(0.8)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.Start)

      // 取消收藏按钮
      Column() {
        Image($r('sys.media.ohos_ic_public_ok_filled'))
          .width(30)
          .height(30)
          .fillColor('#E74C3C')
          .onClick(() => {
            this.showRemoveDialog(book, index)
          })
          .padding(8)
          .borderRadius(16)
          .backgroundColor(Color.White)

        Text('已收藏')
          .fontSize(10)
          .fontColor('#E74C3C')
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Center)
      .margin({ right: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 12,
      color: '#E8E8E8',
      offsetX: 0,
      offsetY: 4
    })
  }

  // 显示取消收藏确认对话框
  showRemoveDialog(book: Book, index: number) {
    promptAction.showDialog({
      title: '取消收藏',
      message: `确定要取消收藏《${book.name}》吗？`,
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
        this.removeFromCollection(index)
      }
    })
  }

  // 从收藏中移除
  async removeFromCollection(index: number) {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()
    
    if (!currentUserId) {
      promptAction.showToast({
        message: '请先登录',
        duration: 1500
      })
      return
    }

    const book = this.collectedBooks[index]
    const bookIndex = book.book_index
    
    if (bookIndex < 0) {
      promptAction.showToast({
        message: '书籍信息错误',
        duration: 1500
      })
      return
    }

    try {
      const favoriteTable = FavoriteTable.getInstance()
      const result = await favoriteTable.removeFavorite(currentUserId, bookIndex)
      
      if (result.success) {
        animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
          this.collectedBooks.splice(index, 1)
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
      console.error('取消收藏失败:', error)
      promptAction.showToast({
        message: '取消收藏失败，请重试',
        duration: 1500
      })
    }
  }
} 