import { Book, BookTable } from '../utils/BookTable'
import router from '@ohos.router'
import mediaQuery from '@ohos.mediaquery'

@Component
export default struct Fenlei {
  @State categories: string[] = []
  @State selectedCategory: string = ''
  @State books: Book[] = []
  @State listOpacity: number = 0
  @State categoryOpacity: number = 0
  @State gridColumns: number = 3
  @State gridGap: number = 16
  @State cardWidth: number = 80
  @State fontSize: number = 16
  @State pagePadding: number = 16
  @State isTablet: boolean = false
  @State isLargeTablet: boolean = false

  async loadCategories() {
    try {
      const bookTable = BookTable.getInstance()
      const categories = await bookTable.getCategories()
      this.categories = categories
      if (categories.length > 0) {
        this.selectedCategory = categories[0]
        await this.loadBooksByCategory(categories[0])
      }
    } catch (error) {
      console.error('加载分类失败:', error)
    }
  }

  async loadBooksByCategory(category: string) {
    try {
      const bookTable = BookTable.getInstance()
      const books = await bookTable.getBooksByCategory(category)
      this.books = books
    } catch (error) {
      console.error('加载书籍失败:', error)
    }
  }

  initMediaQuery() {
    const mqTablet = mediaQuery.matchMediaSync('(min-width: 600vp)')
    const mqLargeTablet = mediaQuery.matchMediaSync('(min-width: 900vp)')

    this.updateLayoutConfig(mqTablet.matches, mqLargeTablet.matches)

    mqTablet.on('change', (res) => {
      this.updateLayoutConfig(res.matches, mqLargeTablet.matches)
    })

    mqLargeTablet.on('change', (res) => {
      this.updateLayoutConfig(mqTablet.matches, res.matches)
    })
  }

  updateLayoutConfig(isTablet: boolean, isLargeTablet: boolean) {
    this.isTablet = isTablet
    this.isLargeTablet = isLargeTablet

    if (isLargeTablet) {
      this.gridColumns = 6
      this.gridGap = 24
      this.cardWidth = 100
      this.fontSize = 18
      this.pagePadding = 24
    } else if (isTablet) {
      this.gridColumns = 5
      this.gridGap = 20
      this.cardWidth = 90
      this.fontSize = 17
      this.pagePadding = 20
    } else {
      this.gridColumns = 3
      this.gridGap = 16
      this.cardWidth = 80
      this.fontSize = 16
      this.pagePadding = 16
    }
  }

  getGridColumnsTemplate(): string {
    return Array(this.gridColumns).fill('1fr').join(' ')
  }

  build() {
    Column() {
      Text('图书分类')
        .fontSize(this.isLargeTablet ? 28 : this.isTablet ? 26 : 24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C3E50')
        .width('100%')
        .margin({ bottom: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16 })
        .textAlign(TextAlign.Start)
        .padding({ left: this.pagePadding, right: this.pagePadding })

      Scroll() {
        Row() {
          ForEach(this.categories, (category: string) => {
            this.CategoryItem(category)
          }, (category: string) => category)
        }
        .padding({ left: this.pagePadding, right: this.pagePadding })
      }
      .scrollBar(BarState.Off)
      .scrollable(ScrollDirection.Horizontal)
      .width('100%')
      .height(this.isLargeTablet ? 60 : this.isTablet ? 56 : 52)
      .margin({ bottom: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16 })
      .opacity(this.categoryOpacity)

      if (this.books.length > 0) {
        Grid() {
          ForEach(this.books, (book: Book) => {
            GridItem() {
              this.BookCard(book)
            }
            .onClick(() => {
              const originalIndex = book.book_index
              router.pushUrl({
                url: 'pages/BookDetail',
                params: { book, bookIndex: originalIndex }
              })
            })
          }, (book: Book) => `fenlei_${book.name}`)
        }
        .columnsTemplate(this.getGridColumnsTemplate())
        .columnsGap(this.gridGap)
        .rowsGap(this.gridGap)
        .width('100%')
        .padding({ left: this.pagePadding, right: this.pagePadding, bottom: 20 })
        .opacity(this.listOpacity)
      } else {
        Column() {
          Image($r('app.media.fenlei_no'))
            .width(this.isLargeTablet ? 120 : this.isTablet ? 100 : 80)
            .height(this.isLargeTablet ? 120 : this.isTablet ? 100 : 80)
            .fillColor('#BDC3C7')
            .opacity(0.3)
            .margin({ bottom: this.isLargeTablet ? 20 : this.isTablet ? 16 : 12 })

          Text('暂无分类，登录了解更多')
            .fontSize(this.isLargeTablet ? 18 : this.isTablet ? 16 : 14)
            .fontColor('#95A5A6')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .opacity(this.listOpacity)
      }
    }
    .width('100%')
    .height('100%')
    .padding({ top: 40, bottom: 20 })
    .backgroundColor('#F5F7FA')
    .onAppear(() => {
      this.initMediaQuery()
      this.loadCategories()
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 200 }, () => {
        this.categoryOpacity = 1
      })
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 400 }, () => {
        this.listOpacity = 1
      })
    })
  }

  @Builder CategoryItem(category: string) {
    Column() {
      Text(category)
        .fontSize(this.fontSize)
        .fontWeight(this.selectedCategory === category ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#34495E')
    }
    .padding({
      left: this.isLargeTablet ? 24 : this.isTablet ? 20 : 16,
      right: this.isLargeTablet ? 24 : this.isTablet ? 20 : 16,
      top: this.isLargeTablet ? 10 : this.isTablet ? 8 : 6,
      bottom: this.isLargeTablet ? 10 : this.isTablet ? 8 : 6
    })
    .backgroundColor(this.selectedCategory === category ? '#3498DB' : '#FFFFFF')
    .borderRadius(this.isLargeTablet ? 20 : this.isTablet ? 18 : 16)
    .shadow({
      radius: this.selectedCategory === category ? 8 : 4,
      color: this.selectedCategory === category ? '#3498DB40' : '#E8E8E8',
      offsetX: 0,
      offsetY: 2
    })
    .margin({ right: this.isLargeTablet ? 12 : this.isTablet ? 10 : 8 })
    .onClick(() => {
      if (this.selectedCategory !== category) {
        this.selectedCategory = category
        this.loadBooksByCategory(category)
      }
    })
  }

  @Builder BookCard(book: Book) {
    Column() {
      Image(book.img)
        .width('100%')
        .aspectRatio(2 / 3)
        .borderRadius(this.isLargeTablet ? 12 : this.isTablet ? 10 : 8)
        .objectFit(ImageFit.Cover)
        .shadow({ radius: 6, color: '#00000015', offsetX: 0, offsetY: 2 })

      Text(book.name)
        .fontSize(this.isLargeTablet ? 14 : this.isTablet ? 13 : 12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2C3E50')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding(this.isLargeTablet ? 16 : this.isTablet ? 14 : 12)
    .backgroundColor('#FFFFFF')
    .borderRadius(this.isLargeTablet ? 16 : this.isTablet ? 14 : 12)
    .shadow({ radius: 8, color: '#E8E8E8', offsetX: 0, offsetY: 2 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
