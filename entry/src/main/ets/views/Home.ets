import {Book, BookTable} from '../utils/BookTable'
import router from '@ohos.router'
import mediaQuery from '@ohos.mediaquery'
import { StorageUtil } from '../utils/StorageUtil'
@Component
export default struct Home{
  @State booklist: Book[] = []
  @State filteredBooklist: Book[] = []
  @State featuredBooks: Book[] = []
  @State searchText: string = ''
  @State isSearchFocused: boolean = false
  @State listOpacity: number = 0
  @State searchBarOffset: number = -30
  @State searchBarOpacity: number = 0
  @State gridOpacity: number = 0
  @State gridColumns: number = 3
  @State gridGap: number = 16
  @State cardWidth: number = 80
  @State fontSize: number = 16
  @State pagePadding: number = 16
  @State isTablet: boolean = false
  @State isLargeTablet: boolean = false
  @State currentIndex: number = 0
  @State carouselOpacity: number = 0
  @State searchHistory: string[] = []
  @State showSearchHistory: boolean = false

  async loadBooksFromDatabase() {
    try {
      const bookTable = BookTable.getInstance()
      const books = await bookTable.getAllBooks()
      this.booklist = books
      this.filteredBooklist = books
      this.featuredBooks = books.slice(0, 6)
    } catch (error) {
      console.error('加载书籍数据失败:', error)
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
      this.gridColumns = 6    // 大平板6列
      this.gridGap = 24       // 大平板间距24vp
      this.cardWidth = 100     // 大平板卡片宽度
      this.fontSize = 18       // 大平板字体大小
      this.pagePadding = 24    // 大平板内边距
    } else if (isTablet) {
      this.gridColumns = 5    // 平板5列
      this.gridGap = 20       // 平板间距20vp
      this.cardWidth = 90      // 平板卡片宽度
      this.fontSize = 17       // 平板字体大小
      this.pagePadding = 20    // 平板内边距
    } else {
      this.gridColumns = 3    // 手机3列
      this.gridGap = 16       // 手机间距16vp
      this.cardWidth = 80      // 手机卡片宽度
      this.fontSize = 16       // 手机字体大小
      this.pagePadding = 16    // 手机内边距
    }
  }

  getGridColumnsTemplate(): string {
    return Array(this.gridColumns).fill('1fr').join(' ')
  }

  async loadSearchHistory() {
    try {
      console.log('开始加载搜索历史...')
      const storageUtil = StorageUtil.getInstance()
      const history = await storageUtil.loadSearchHistory()
      console.log('从StorageUtil加载到的搜索历史:', history)
      this.searchHistory = history
      console.log('设置到组件后的搜索历史:', this.searchHistory)
      console.log('搜索历史长度:', this.searchHistory.length)
    } catch (error) {
      console.error('加载搜索记录失败:', error)
    }
  }

  async handleSearch(searchText: string) {
    console.log('handleSearch被调用, searchText:', searchText)
    if (searchText.trim() !== '') {
      const storageUtil = StorageUtil.getInstance()
      await storageUtil.addSearchHistory(searchText)
      await this.loadSearchHistory()
      console.log('搜索历史加载完成, 当前历史:', this.searchHistory)
    }
    this.filterBooks()
  }

  async clearSearchHistory() {
    try {
      const storageUtil = StorageUtil.getInstance()
      await storageUtil.clearSearchHistory()
      this.searchHistory = []
    } catch (error) {
      console.error('清除搜索记录失败:', error)
    }
  }

  filterBooks() {
    if (this.searchText.trim() === '') {
      this.filteredBooklist = this.booklist
    } else {
      this.filteredBooklist = this.booklist.filter((book: Book) => {
        return book.name.toLowerCase().includes(this.searchText.toLowerCase()) ||
        book.zuozhe.toLowerCase().includes(this.searchText.toLowerCase())
      })
    }
  }

  build(){
    Column() {
      this.SearchBar()

      if (this.showSearchHistory) {
        this.SearchHistoryPanel()
      }

      List({ space: 20,}) {
        if (this.searchText.trim() === '') {
          ListItem() {
            this.BookGrid()
          }
          .width('100%')
          .margin({ bottom: 10 })

          ListItem() {
            this.Carousel()
          }
          .width('100%')
        }

        ListItem() {
          this.OriginalBookList()
        }
        .width('100%')
      }
      .width('100%')
      .flexGrow(1)
      .backgroundColor('#F5F7FA')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ top: 40, left: this.pagePadding, right: this.pagePadding, bottom: 20 })
    .onAppear(async () => {
      this.initMediaQuery()
      this.loadBooksFromDatabase()
      await this.loadSearchHistory()
      
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 100 }, () => {
        this.searchBarOpacity = 1
        this.searchBarOffset = 0
      })
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 400 }, () => {
        this.gridOpacity = 1
      })
      animateTo({ duration: 600, curve: Curve.EaseOut, delay: 550 }, () => {
        this.carouselOpacity = 1
      })
      animateTo({ duration: 800, curve: Curve.EaseOut, delay: 700 }, () => {
        this.listOpacity = 1
      })
    })
  }

  @Builder SearchBar() {
    Column() {
      Row() {
        Image($r('sys.media.ohos_ic_public_search_filled'))
          .width(this.isLargeTablet ? 24 : this.isTablet ? 22 : 20)
          .height(this.isLargeTablet ? 24 : this.isTablet ? 22 : 20)
          .fillColor('#95A5A6')
          .margin({ right: this.isLargeTablet ? 16 : this.isTablet ? 14 : 12 })
        TextInput({ placeholder: '搜索书名或作者...', text: this.searchText })
          .layoutWeight(1)
          .backgroundColor('transparent')
          .border({ width: 0 })
          .fontSize(this.fontSize)
          .placeholderColor('#BDC3C7')
          .onChange((value: string) => {
            this.searchText = value
            this.filterBooks()
          })
          .onSubmit(() => {
            this.handleSearch(this.searchText)
          })
          .onFocus(async () => {
            animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
              this.isSearchFocused = true
            })
            this.showSearchHistory = true
            console.log('搜索框获得焦点，重新加载搜索历史')
            await this.loadSearchHistory()
          })
          .onBlur(() => {
            animateTo({ duration: 200, curve: Curve.EaseInOut }, () => {
              this.isSearchFocused = false
            })
            setTimeout(() => {
              this.showSearchHistory = false
            }, 300)
          })
      }
      .width('100%')
      .height(this.isLargeTablet ? 56 : this.isTablet ? 52 : 48)
      .padding({ left: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16, right: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16 })
      .backgroundColor('#F8F9FA')
      .borderRadius(this.isLargeTablet ? 16 : this.isTablet ? 14 : 12)
      .border({
        width: 2,
        color: this.isSearchFocused ? '#3498DB' : 'transparent',
        style: BorderStyle.Solid
      })
      .shadow({
        radius: this.isSearchFocused ? (this.isLargeTablet ? 16 : this.isTablet ? 14 : 12) : (this.isLargeTablet ? 8 : this.isTablet ? 7 : 6),
        color: this.isSearchFocused ? '#3498DB20' : '#E8E8E8',
        offsetX: 0,
        offsetY: 2
      })
      .scale({ x: this.isSearchFocused ? 1.02 : 1.0 })
      .animation({ duration: 200, curve: Curve.EaseInOut })
    }
    .width('100%')
    .margin({ bottom: 20 })
    .opacity(this.searchBarOpacity)
    .translate({ y: this.searchBarOffset })
  }

  @Builder SearchHistoryPanel() {
    Column() {
      Row() {
        Text('搜索历史')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        if (this.searchHistory.length > 0) {
          Text('清空')
            .fontSize(14)
            .fontColor('#999999')
            .onClick(() => {
              this.clearSearchHistory()
            })
            .margin({ right: 12 })
        }
        
        Text('关闭')
          .fontSize(14)
          .fontColor('#3498DB')
          .onClick(() => {
            this.showSearchHistory = false
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      
      if (this.searchHistory.length > 0) {
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
          ForEach(this.searchHistory, (item: string, index: number) => {
            Text(item)
              .fontSize(14)
              .fontColor('#666666')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .margin({ right: 12, bottom: 12 })
              .backgroundColor('#F5F7FA')
              .borderRadius(16)
              .onClick(() => {
                this.searchText = item
                this.handleSearch(item)
              })
          }, (item: string, index: number) => `history_${index}`)
        }
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 16 })
      } else {
        Text('暂无搜索历史')
          .fontSize(14)
          .fontColor('#999999')
          .padding({ left: 16, right: 16, top: 20, bottom: 20 })
      }
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 20 })
    .shadow({ radius: 8, color: '#00000010', offsetX: 0, offsetY: 2 })
  }

  @Builder Carousel() {
    Column() {
      Swiper() {
        ForEach([$r('app.media.muzai'), $r('app.media.xiyu'), $r('app.media.dushuri')], (item: Resource, index: number) => {
          Image(item)
            .width('100%')
            .height(this.isLargeTablet ? 240 : this.isTablet ? 200 : 160)
            .borderRadius(this.isLargeTablet ? 16 : this.isTablet ? 14 : 12)
            .objectFit(ImageFit.Cover)
            .shadow({ radius: 8, color: '#00000020', offsetX: 0, offsetY: 4 })
        }, (item: Resource, index: number) => `carousel_${index}`)
      }
      .index(this.currentIndex)
      .indicator(new DotIndicator().itemWidth(8).itemHeight(8).selectedItemWidth(24).color('#BDC3C7').selectedColor('#3498DB'))
      .loop(true)
      .autoPlay(true)
      .interval(3000)
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .width('100%')
      .height(this.isLargeTablet ? 240 : this.isTablet ? 200 : 160)
    }
    .width('100%')
    .opacity(this.carouselOpacity)
  }

  @Builder BookGrid() {
    Column() {
      Text('精选图书')
        .fontSize(this.isLargeTablet ? 24 : this.isTablet ? 22 : 20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C3E50')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: this.isLargeTablet ? 16 : this.isTablet ? 14 : 12 })
        .opacity(this.gridOpacity)
      Grid() {
        ForEach(this.featuredBooks, (book: Book) => {
          GridItem() {
            this.GridBookCard(book)
          }
          .onClick(() => {
            const originalIndex = book.book_index
            router.pushUrl({
              url: 'pages/BookDetail',
              params: { book, bookIndex: originalIndex }
            })
          })
        }, (book: Book) => `grid_${book.name}`)
      }
      .columnsTemplate(this.getGridColumnsTemplate())
      .columnsGap(this.gridGap)
      .rowsGap(this.gridGap)
      .width('100%')
      .backgroundColor('#F8F9FA')
      .borderRadius(this.isLargeTablet ? 16 : this.isTablet ? 14 : 12)
      .padding(this.gridGap)
      .opacity(this.gridOpacity)
    }
    .width('100%')
    .padding({ bottom: 10 })
  }

  @Builder GridBookCard(book: Book) {
    Column() {
      Image(book.img)
        .width('100%')
        .aspectRatio(2/3)
        .borderRadius(this.isLargeTablet ? 10 : this.isTablet ? 9 : 8)
        .objectFit(ImageFit.Cover)
        .shadow({ radius: 6, color: '#00000015', offsetX: 0, offsetY: 2 })
      Text(book.name)
        .fontSize(this.isLargeTablet ? 14 : this.isTablet ? 13 : 12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2C3E50')
        .maxLines(1)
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

  @Builder OriginalBookList() {
    Column() {
      Text('更多图书')
        .fontSize(this.isLargeTablet ? 24 : this.isTablet ? 22 : 20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2C3E50')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: this.isLargeTablet ? 16 : this.isTablet ? 14 : 12 })
        .opacity(this.gridOpacity)

      ForEach(this.filteredBooklist, (book: Book, index: number) => {
        Column(){
          this.BookCard(book, index)
        }
        .onClick(() => {
          const originalIndex = book.book_index
          router.pushUrl({
            url: 'pages/BookDetail',
            params: { book, bookIndex: originalIndex }
          })
        })
      }, (book: Book, index: number) => `${book.name}_${index}`)
    }
    .width('100%')
    .opacity(this.listOpacity)
    .animation({ duration: 600, curve: Curve.EaseOut, delay: 400 })
  }

  @Builder BookCard(book: Book, index: number) {
    Row() {
      Image(book.img)
        .width(this.isLargeTablet ? 100 : this.isTablet ? 90 : 80)
        .height(this.isLargeTablet ? 140 : this.isTablet ? 125 : 110)
        .borderRadius(this.isLargeTablet ? 10 : this.isTablet ? 9 : 8)
        .objectFit(ImageFit.Cover)
        .shadow({
          radius: 8,
          color: '#00000020',
          offsetX: 2,
          offsetY: 4
        })
      Column() {
        Text(book.name)
          .fontSize(this.isLargeTablet ? 20 : this.isTablet ? 19 : 18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2C3E50')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ bottom: 6 })
        Text(`作者：${book.zuozhe}`)
          .fontSize(this.isLargeTablet ? 16 : this.isTablet ? 15 : 14)
          .fontColor('#7F8C8D')
          .width('100%')
          .margin({ bottom: 4 })
        Text(`出版社：${book.chubanshe}`)
          .fontSize(this.isLargeTablet ? 14 : this.isTablet ? 13 : 12)
          .fontColor('#95A5A6')
          .width('100%')
          .margin({ bottom: 8 })
        Text(book.jianjie)
          .fontSize(this.isLargeTablet ? 15 : this.isTablet ? 14 : 13)
          .fontColor('#34495E')
          .maxLines(this.isLargeTablet ? 3 : this.isTablet ? 2 : 2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .lineHeight(this.isLargeTablet ? 22 : this.isTablet ? 20 : 18)
          .opacity(0.8)
      }
      .layoutWeight(1)
      .padding({ left: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16 })
      .justifyContent(FlexAlign.Start)
      Image($r('sys.media.ohos_ic_public_arrow_right'))
        .width(this.isLargeTablet ? 20 : this.isTablet ? 18 : 16)
        .height(this.isLargeTablet ? 20 : this.isTablet ? 18 : 16)
        .fillColor('#BDC3C7')
        .margin({ right: this.isLargeTablet ? 12 : this.isTablet ? 10 : 8 })
    }
    .width('100%')
    .padding(this.isLargeTablet ? 20 : this.isTablet ? 18 : 16)
    .backgroundColor('#FFFFFF')
    .borderRadius(this.isLargeTablet ? 20 : this.isTablet ? 18 : 16)
    .shadow({
      radius: this.isLargeTablet ? 16 : this.isTablet ? 14 : 12,
      color: '#E8E8E8',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ bottom: this.isLargeTablet ? 20 : this.isTablet ? 18 : 16 })
  }
}
