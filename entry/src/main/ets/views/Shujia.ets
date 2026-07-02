import router from '@ohos.router'
import promptAction from '@ohos.promptAction'
import { Book, BookTable } from '../utils/BookTable'
import { UserSession } from '../utils/UserSession'
import { BorrowTable, BorrowRecord } from '../utils/BorrowTable'

// 图书数据结构
interface BorrowedBook {
  book: Book
  borrowDate: string
  borrowDays: number
  recordId?: number
}

// 展示模式枚举
type DisplayMode = 'list' | 'grid'

@Component
export default struct Shujia {
  @State borrowedBooks: BorrowedBook[] = []
  @State titleOpacity: number = 0
  @State titleOffset: number = -30
  @State listOpacity: number = 0
  @State gridColumns: number = 3
  @State displayMode: DisplayMode = 'list' // 列表/宫格切换状态，默认列表

  // 生成宫格列数模板
  getGridColumnsTemplate(): string {
    return Array(this.gridColumns).fill('1fr').join(' ')
  }
  // 加载用户的图书
  private async loadUserBorrows() {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (!currentUserId) {
      console.warn('用户未登录，无法加载记录')
      return
    }
    try {
      const borrowTable = BorrowTable.getInstance()
      const bookTable = BookTable.getInstance()
      const borrowRecords = await borrowTable.getUserCurrentBorrowsWithDetails(currentUserId)

      // 将记录转换为界面显示的格式
      const borrowedBooks: BorrowedBook[] = []
      for (const record of borrowRecords) {
        if (record.book_index >= 0) {
          const book = await bookTable.getBookByIndex(record.book_index)
          if (book) {
            const borrowDate = new Date(record.borrow_date! * 1000)
            const currentDate = new Date()
            const borrowDays = Math.floor((currentDate.getTime() - borrowDate.getTime()) / (1000 * 60 * 60 * 24))

            borrowedBooks.push({
              book: book,
              borrowDate: borrowDate.toLocaleDateString('zh-CN'),
              borrowDays: borrowDays,
              recordId: record.id!
            })
          }
        }
      }
      this.borrowedBooks = borrowedBooks
    } catch (error) {
      console.error('加载失败:', error)
      this.borrowedBooks = []
    }
  }

  // 切换展示模式（列表↔宫格）
  toggleDisplayMode() {
    this.displayMode = this.displayMode === 'list' ? 'grid' : 'list';
  }

  build() {
    Column() {
      // 顶部标题+切换按钮 行布局
      Row() {
        // 页面标题
        Text('我的书架')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })

        // 右侧空白占位，推挤切换按钮到右上角
        Blank()

        // 列表/宫格切换按钮（右上角）
        Image(this.displayMode === 'list'
          ? $r('app.media.gongge')
          : $r('app.media.liebiao')
        )
          .width(50)
          .height(50)
          .fillColor('#3498DB')
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .shadow({ radius: 6, color: '#E8E8E8', offsetX: 0, offsetY: 2 })
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })
          .onClick(() => {
            this.toggleDisplayMode();
          })

      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 20 })

      // 图书数量统计
      if (this.borrowedBooks.length > 0) {
        Text(`当前书架 ${this.borrowedBooks.length} 本图书`)
          .fontSize(14)
          .fontColor('#7F8C8D')
          .margin({ bottom: 20, left: 20 })
          .opacity(this.titleOpacity)
          .translate({ y: this.titleOffset })

        // 列表/宫格切换展示
        if (this.displayMode === 'list') {
          // 列表模式
          List({ space: 16 }) {
            ForEach(this.borrowedBooks, (borrowedItem: BorrowedBook, index: number) => {
              ListItem() {
                this.BorrowedBookCard(borrowedItem, index)
              }
              .onClick(() => {
                // 跳转到图书详情页
                const bookIndex = borrowedItem.book.book_index
                router.pushUrl({
                  url: 'pages/BookDetail',
                  params: {
                    book: borrowedItem.book,
                    bookIndex: bookIndex
                  }
                })
              })
            }, (borrowedItem: BorrowedBook, index: number) => `${borrowedItem.book.name}_${index}_list`)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16 })
          .scrollBar(BarState.Off)
          .opacity(this.listOpacity)
          .animation({ duration: 600, curve: Curve.EaseOut, delay: 400 })
        } else {
          // 宫格模式（适配手机/平板，等间距无重叠）
          Grid() {
            ForEach(this.borrowedBooks, (borrowedItem: BorrowedBook) => {
              GridItem() {
                this.GridBorrowedBookCard(borrowedItem)
              }
              .onClick(() => {
                // 宫格跳转详情页，与列表逻辑一致
                const bookIndex = borrowedItem.book.book_index
                router.pushUrl({
                  url: 'pages/BookDetail',
                  params: {
                    book: borrowedItem.book,
                    bookIndex: bookIndex
                  }
                })
              })
            }, (borrowedItem: BorrowedBook) => `${borrowedItem.book.name}_${borrowedItem.recordId}_grid`)
          }
          .columnsTemplate(this.getGridColumnsTemplate()) // 配置列数
          .columnsGap(16) // 配置列间距
          .rowsGap(16) // 配置行间距
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16 })
          .scrollBar(BarState.Off)
          .opacity(this.listOpacity)
          .animation({ duration: 600, curve: Curve.EaseOut, delay: 400 })
        }
      } else {
        // 空状态页面
        Column() {
          Image($r('app.media.shujia_no'))
            .width(80)
            .height(80)
            .fillColor('#BDC3C7')
            .margin({ bottom: 20 })
          Text('暂无书籍')
            .fontSize(18)
            .fontColor('#7F8C8D')
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 8 })
          Text('去书城加入一些好书吧')
            .fontSize(14)
            .fontColor('#95A5A6')
            .margin({ bottom: 30 })
          Button('去书城')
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
      Blank().height(80) // 为底部Tab预留空间
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .padding({ top: 0, bottom: 0 })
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
    .onVisibleAreaChange([0.0, 1.0], (isExpanding: boolean, currentRatio: number) => {
      if (isExpanding && currentRatio >= 1.0) {
        this.loadUserBorrows()
      }
    })
  }

  // 列表图书卡片组件
  @Builder BorrowedBookCard(borrowedItem: BorrowedBook, index: number) {
    Row() {
      // 图书封面
      Image(borrowedItem.book.img)
        .width(80)
        .height(110)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .shadow({ radius: 8, color: '#00000020', offsetX: 2, offsetY: 4 })
      // 图书信息
      Column() {
        Text(borrowedItem.book.name)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ bottom: 6 })
        Text(`作者：${borrowedItem.book.zuozhe}`)
          .fontSize(14)
          .fontColor('#7F8C8D')
          .width('100%')
          .margin({ bottom: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16 })
      .justifyContent(FlexAlign.Start)
      // 删除按钮
      Column() {
        Button('删除')
          .width(60)
          .height(32)
          .backgroundColor('#F39C12')
          .borderRadius(16)
          .fontSize(12)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .onClick(() => {
            this.showReturnDialog(borrowedItem, index)
          })
          .shadow({ radius: 4, color: '#F39C1240', offsetX: 0, offsetY: 2 })
      }
      .alignItems(HorizontalAlign.Center)
      .margin({ right: 8 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({ radius: 12, color: '#E8E8E8', offsetX: 0, offsetY: 4 })
  }
  // 宫格图书卡片
  @Builder GridBorrowedBookCard(borrowedItem: BorrowedBook) {
    Column() {
      // 图书封面
      Image(borrowedItem.book.img)
        .width('100%')
        .aspectRatio(2/3)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
        .shadow({ radius: 6, color: '#00000015', offsetX: 0, offsetY: 2 })
      // 书名
      Text(borrowedItem.book.name)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2C3E50')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 })
      Text(`作者：${borrowedItem.book.zuozhe}`)
        .fontSize(14)
        .fontColor('#7F8C8D')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ bottom: 4 })
      // 天数
      // Text(`以加入${borrowedItem.borrowDays}天`)
      //   .fontSize(12)
      //   .fontColor(borrowedItem.borrowDays > 7 ? '#E74C3C' : '#7F8C8D')
      //   .width('100%')
      //   .margin({ top: 4 })
      // 删除按钮
      Button('删除')
        .width('80%')
        .height(32)
        .backgroundColor('#F39C12')
        .borderRadius(16)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .margin({ top: 8 })
        .onClick(() => {
          this.showReturnDialog(borrowedItem, this.borrowedBooks.findIndex(item => item.recordId === borrowedItem.recordId))
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({ radius: 8, color: '#E8E8E8', offsetX: 0, offsetY: 2 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  // 显示删除确认对话框
  showReturnDialog(borrowedItem: BorrowedBook, index: number) {
    promptAction.showDialog({
      title: '删除图书',
      message: `确定将《${borrowedItem.book.name}》从书架中删除吗？`,
      buttons: [
        { text: '取消', color: '#95A5A6' },
        { text: '确定删除', color: '#FF0000' }
      ]
    }).then((result) => {
      if (result.index === 1) { // 点击了确定删除
        this.returnBook(index)
      }
    })
  }

  // 删除图书
  async returnBook(index: number) {
    const userSession = UserSession.getInstance()
    const currentUserId = userSession.getCurrentUserId()

    if (!currentUserId) {
      promptAction.showToast({ message: '请先登录', duration: 2000 })
      return
    }
    const borrowedItem = this.borrowedBooks[index]
    const bookIndex = borrowedItem.book.book_index

    if (bookIndex < 0) {
      promptAction.showToast({ message: '书籍信息错误', duration: 2000 })
      return
    }
    try {
      const borrowTable = BorrowTable.getInstance()
      const result = await borrowTable.returnBook(currentUserId, bookIndex)

      if (result.success) {
        animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
          this.borrowedBooks.splice(index, 1)
        })
        promptAction.showToast({
          message: `《${borrowedItem.book.name}》删除成功！`,
          duration: 2500
        })
      } else {
        promptAction.showToast({ message: result.message, duration: 2000 })
      }
    } catch (error) {
      console.error('删除图书失败:', error)
      promptAction.showToast({ message: '删除失败，请重试', duration: 2000 })
    }
  }
}