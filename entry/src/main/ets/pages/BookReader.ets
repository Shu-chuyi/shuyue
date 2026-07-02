import router from '@ohos.router'
import { Book, BookTable } from '../utils/BookTable'
import { BookContent, BookContentTable, Chapter } from '../utils/BookContentTable'
import { Bookmark, StorageUtil } from '../utils/StorageUtil'
import { UserSession } from '../utils/UserSession'
import promptAction from '@ohos.promptAction'
import common from '@ohos.app.ability.common'
import display from '@ohos.display'

@Entry
@Component
struct BookReader {
  @State book: Book | null = null
  @State bookId: string = ''
  @State currentChapterIndex: number = 0
  @State currentPageIndex: number = 0
  @State showMenu: boolean = false
  @State showBottomBar: boolean = false
  @State showSettings: boolean = false
  @State showCatalog: boolean = false
  @State fontSize: number = 16
  @State lineSpacing: number = 1.5
  @State theme: string = 'light' // light, dark, sepia
  @State chapters: Chapter[] = []
  @State pages: string[][] = [] // 存储每个章节的分页内容
  @State currentTime: string = ''
  @State totalPages: number = 0
  @State currentTotalPage: number = 0
  @State progress: number = 0
  @State screenWidth: number = 0
  @State screenHeight: number = 0
  @State bookmarks: Bookmark[] = []
  @State catalogTabIndex: number = 0 // 0: 目录, 1: 书签
  private timeIntervalId: number = -1

  private storageUtil: StorageUtil = StorageUtil.getInstance()
  private userSession: UserSession = UserSession.getInstance()
  private abilityContext: common.UIAbilityContext = getContext(this) as common.UIAbilityContext

  aboutToAppear() {
    // 初始化StorageUtil的context
    this.storageUtil.setAbilityContext(this.abilityContext)

    // 获取屏幕尺寸
    try {
      let displayClass = display.getDefaultDisplaySync()
      this.screenWidth = px2vp(displayClass.width)
      this.screenHeight = px2vp(displayClass.height)
    } catch (exception) {
      console.error('Failed to obtain the default display object. Code: ' + JSON.stringify(exception))
    }

    // 获取传递的图书信息
    interface r {
      book: Book
    }
    const params = router.getParams() as r
    if (params && params.book) {
      this.book = params.book
      this.bookId = params.book.name
      this.loadBookContent()
      this.loadBookmarks()
      this.startTimeUpdate()
    }
  }

  aboutToDisappear() {
    // 清除定时器
    if (this.timeIntervalId !== -1) {
      clearInterval(this.timeIntervalId)
      this.timeIntervalId = -1
    }
    // 页面销毁时保存进度
    this.saveProgress()
    this.storageUtil.forceSave()
  }

  // 加载书签
  async loadBookmarks() {
    if (!this.book) return
    this.bookmarks = await this.storageUtil.loadBookmarks(this.bookId)
  }

  // 检查当前页是否已添加书签
  isCurrentPageBookmarked(): boolean {
    if (!this.book) return false
    return this.bookmarks.some(bookmark =>
    bookmark.chapterIndex === this.currentChapterIndex &&
      bookmark.pageIndex === this.currentPageIndex
    )
  }

  // 切换书签状态（添加/删除）
  async toggleBookmark() {
    if (!this.book) return

    if (this.isCurrentPageBookmarked()) {
      // 删除书签
      this.bookmarks = this.bookmarks.filter(bookmark =>
      !(bookmark.chapterIndex === this.currentChapterIndex &&
        bookmark.pageIndex === this.currentPageIndex)
      )
    } else {
      // 添加书签
      const chapterTitle = this.chapters[this.currentChapterIndex]?.title || `第${this.currentChapterIndex + 1}章`
      const content = this.pages[this.currentChapterIndex]?.[this.currentPageIndex] || ''
      const previewContent = content.substring(0, 20).replace(/\n/g, ' ') + (content.length > 20 ? '...' : '')

      const newBookmark: Bookmark = {
        id: new Date().getTime().toString(),
        bookId: this.bookId,
        chapterIndex: this.currentChapterIndex,
        pageIndex: this.currentPageIndex,
        title: chapterTitle,
        content: previewContent,
        timestamp: new Date().getTime()
      }
      this.bookmarks.push(newBookmark)
      // 按时间倒序排列
      this.bookmarks.sort((a, b) => b.timestamp - a.timestamp)
    }

    await this.storageUtil.saveBookmarks(this.bookId, this.bookmarks)
  }

  // 删除指定书签
  async deleteBookmark(bookmarkId: string) {
    if (!this.book) return
    this.bookmarks = this.bookmarks.filter(b => b.id !== bookmarkId)
    await this.storageUtil.saveBookmarks(this.bookId, this.bookmarks)
  }

  // 跳转到书签位置
  jumpToBookmark(bookmark: Bookmark) {
    this.currentChapterIndex = bookmark.chapterIndex
    this.currentPageIndex = bookmark.pageIndex
    this.updateCurrentTotalPage()
    this.updateProgress()
    this.saveProgress()
    this.showCatalog = false
    this.showMenu = false
  }

  // 格式化时间戳
  formatTimestamp(timestamp: number): string {
    const date = new Date(timestamp)
    return `${date.getMonth() + 1}/${date.getDate()} ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`
  }

  // 开始时间更新
  startTimeUpdate() {
    this.updateTime()
    this.timeIntervalId = setInterval(() => {
      this.updateTime()
    }, 60000) // 每分钟更新一次
  }

  // 更新当前时间
  updateTime() {
    const now = new Date()
    const hours = now.getHours().toString().padStart(2, '0')
    const minutes = now.getMinutes().toString().padStart(2, '0')
    this.currentTime = `${hours}:${minutes}`
  }

  // 加载书籍内容
  async loadBookContent() {
    if (!this.book) return

    // 从存储中加载阅读进度
    const progress = await this.storageUtil.loadProgress(this.bookId)
    if (progress) {
      this.currentChapterIndex = progress.chapterIndex
      this.currentPageIndex = progress.pageIndex
      this.fontSize = progress.fontSize
      this.theme = progress.theme
      if (progress.lineSpacing) {
        this.lineSpacing = progress.lineSpacing
      }
    }

    // 从数据库中获取书籍内容
    try {
      const bookContentTable = BookContentTable.getInstance()
      const bookContent = await bookContentTable.getBookContent(this.book.name)
      if (bookContent && bookContent.chapters.length > 0) {
        this.chapters = bookContent.chapters.map((chapter: Chapter, index: number) => {
          if (index === 0) {
            return chapter
          }
          return chapter
        })
      } else {
        // 提供示例书籍内容
        this.chapters = [
          {
            title: "第一章 开始",
            content: "这是第一章的内容。\n\n故事开始于一个宁静的小镇，主人公李明是一个普通的大学生，过着平凡的生活。一天，他在图书馆偶然发现了一本古老的书，这本书改变了他的一生。\n\n李明翻开书页，发现里面记载着一个神秘的世界，充满了魔法和冒险。他被书中的内容深深吸引，决定踏上一段奇妙的旅程。\n\n在旅途中，李明遇到了各种各样的人和事，经历了许多挑战和困难。他逐渐成长为一个勇敢的人，学会了面对恐惧和困难。\n\n第一章的内容就到这里，接下来的故事将更加精彩。"
          },
          {
            title: "第二章 冒险",
            content: "第二章开始了。\n\n李明继续他的冒险之旅，来到了一个神秘的森林。森林里充满了未知的危险，但也有美丽的风景。\n\n在森林中，李明遇到了一位神秘的老人，老人告诉了他许多关于这个世界的秘密。李明从中获得了许多智慧和力量。\n\n随着旅程的深入，李明发现自己的使命变得越来越重要。他必须面对一个强大的敌人，保护这个世界的和平。\n\n第二章结束，故事将继续发展。"
          }
        ]
      }
    } catch (error) {
      console.error('从数据库加载书籍内容失败:', error)
      // 提供示例书籍内容
      this.chapters = [
        {
          title: "第一章 开始",
          content: "这是第一章的内容。\n\n故事开始于一个宁静的小镇，主人公李明是一个普通的大学生，过着平凡的生活。一天，他在图书馆偶然发现了一本古老的书，这本书改变了他的一生。\n\n李明翻开书页，发现里面记载着一个神秘的世界，充满了魔法和冒险。他被书中的内容深深吸引，决定踏上一段奇妙的旅程。\n\n在旅途中，李明遇到了各种各样的人和事，经历了许多挑战和困难。他逐渐成长为一个勇敢的人，学会了面对恐惧和困难。\n\n第一章的内容就到这里，接下来的故事将更加精彩。"
        },
        {
          title: "第二章 冒险",
          content: "第二章开始了。\n\n李明继续他的冒险之旅，来到了一个神秘的森林。森林里充满了未知的危险，但也有美丽的风景。\n\n在森林中，李明遇到了一位神秘的老人，老人告诉了他许多关于这个世界的秘密。李明从中获得了许多智慧和力量。\n\n随着旅程的深入，李明发现自己的使命变得越来越重要。他必须面对一个强大的敌人，保护这个世界的和平。\n\n第二章结束，故事将继续发展。"
        }
      ]
    }

    // 计算分页
    this.calculatePages()
  }

  // 计算分页
  calculatePages() {
    this.pages = []
    this.totalPages = 0

    // 如果屏幕尺寸未获取到，则跳过
    if (this.screenWidth === 0 || this.screenHeight === 0) {
      return
    }
    // 根据字体大小、行高和屏幕空间计算每页内容量
    const currentLineHeight = this.fontSize * this.lineSpacing
    // 假设屏幕高度为实际屏幕高度，减去顶部和底部的留白（Text组件padding: top 60, bottom 60）
    // 为了防止任何溢出，这里预留更多的空间
    const availableHeight = this.screenHeight - 140
    // 向下取整，确保行数不会超出可视区域
    const maxLinesPerPage = Math.floor(availableHeight / currentLineHeight)

    // 估算每行平均字符数
    // 减去左右留白（Text组件padding: left 20, right 20）
    const availableWidth = this.screenWidth - 40
    // 由于中文字符宽度与字体大小基本一致，向下取整保证单行不溢出
    const charsPerLine = Math.floor(availableWidth / this.fontSize)

    // 如果计算结果不合理，使用最小默认值
    if (maxLinesPerPage <= 0 || charsPerLine <= 0) {
      return
    }

    this.chapters.forEach((chapter, chapterIndex) => {
      const chapterPages: string[] = []
      const content = chapter.content

      let i = 0
      while (i < content.length) {
        let currentPageLines = 0
        let currentLineChars = 0
        let pageEndIndex = i

        // 模拟排版，逐字符计算直到填满一页
        while (pageEndIndex < content.length) {
          const char = content[pageEndIndex]

          if (char === '\n') {
            currentPageLines++
            currentLineChars = 0
          } else {
            currentLineChars++
            if (currentLineChars > charsPerLine) {
              currentPageLines++
              currentLineChars = 1 // 当前字符移动到下一行
            }
          }

          // 如果行数超过限制，则当前页结束，且不包含当前字符（如果是换行导致的超限，也不包含换行符）
          if (currentPageLines >= maxLinesPerPage) {
            break
          }

          pageEndIndex++
        }

        // 截取当前页内容
        let pageContent = content.substring(i, pageEndIndex)

        // 处理段首空白：如果当前页不是第一页，且以换行符开头，去掉换行符
        // 这样可以避免分页后新的一页开头是大片空白
        if (pageContent.startsWith('\n') && pageContent.length > 1) {
          pageContent = pageContent.substring(1)
          // 同时i也要前进1位，因为我们跳过了这个换行符
          // 但这里我们是在处理截取后的字符串，i的更新是基于pageEndIndex的
          // 所以实际上这里的处理有点微妙。
          // 更好的方式是：如果i位置是换行符，且currentLineChars为0（新起一行），且不是整章开头
          // 但上面的模拟排版已经计算了\n占一行。

          // 简单处理：如果截取的内容以\n开头，展示时去掉，但逻辑上这个\n是被"消费"掉了
        }

        chapterPages.push(pageContent)
        this.totalPages++
        i = pageEndIndex

        // 防止死循环（如果一页连一个字符都放不下）
        if (i === i - pageContent.length && pageContent.length === 0) {
          i++
        }
      }

      this.pages.push(chapterPages)
    })

    // 更新当前总页数和进度
    this.updateCurrentTotalPage()
    this.updateProgress()
  }

  // 更新当前总页数（从开始到当前章节的总页数）
  updateCurrentTotalPage() {
    let total = 0
    for (let i = 0; i < this.currentChapterIndex; i++) {
      total += this.pages[i]?.length || 0
    }
    total += this.currentPageIndex + 1
    this.currentTotalPage = total
  }

  // 更新阅读进度
  updateProgress() {
    if (this.totalPages > 0) {
      this.progress = Math.round((this.currentTotalPage / this.totalPages) * 100)
    } else {
      this.progress = 0
    }
  }

  // 保存阅读进度
  async saveProgress() {
    if (!this.book) return

    await this.storageUtil.saveProgress(
      this.bookId,
      this.currentChapterIndex,
      this.currentPageIndex,
      this.fontSize,
      this.theme,
      'page',
      3,
      this.lineSpacing
    )
  }

  // 上一页
  previousPage() {
    if (this.currentPageIndex > 0) {
      this.currentPageIndex--
    } else if (this.currentChapterIndex > 0) {
      this.currentChapterIndex--
      this.currentPageIndex = (this.pages[this.currentChapterIndex]?.length || 1) - 1
    }
    this.updateCurrentTotalPage()
    this.updateProgress()
    this.saveProgress()
    this.showBottomBar = true
    setTimeout(() => {
      this.showBottomBar = false
    }, 2000)
  }

  // 下一页
  nextPage() {
    if (this.currentPageIndex < (this.pages[this.currentChapterIndex]?.length || 1) - 1) {
      this.currentPageIndex++
    } else if (this.currentChapterIndex < this.chapters.length - 1) {
      this.currentChapterIndex++
      this.currentPageIndex = 0
    }
    this.updateCurrentTotalPage()
    this.updateProgress()
    this.saveProgress()
    this.showBottomBar = true
    setTimeout(() => {
      this.showBottomBar = false
    }, 2000)
  }

  // 调整字体大小
  adjustFontSize(delta: number) {
    // 记录当前阅读位置
    const currentChapter = this.chapters[this.currentChapterIndex]
    const currentPageContent = this.pages[this.currentChapterIndex]?.[this.currentPageIndex] || ''
    const currentChapterContent = currentChapter?.content || ''

    // 计算当前阅读的绝对位置（从章节开始的字符数）
    let currentPosition = 0
    for (let i = 0; i < this.currentPageIndex; i++) {
      currentPosition += this.pages[this.currentChapterIndex]?.[i]?.length || 0
    }

    // 调整字体大小
    this.fontSize = Math.max(12, Math.min(24, this.fontSize + delta))

    // 重新计算分页
    this.calculatePages()

    // 恢复阅读位置
    if (currentChapter) {
      let newPageIndex = 0
      let accumulatedLength = 0

      for (let i = 0; i < this.pages[this.currentChapterIndex]?.length || 0; i++) {
        const pageContent = this.pages[this.currentChapterIndex]?.[i] || ''
        accumulatedLength += pageContent.length
        if (accumulatedLength > currentPosition) {
          newPageIndex = i
          break
        }
      }

      this.currentPageIndex = newPageIndex
      this.updateCurrentTotalPage()
      this.updateProgress()
    }

    this.saveProgress()
  }

  // 调整行间距
  adjustLineSpacing(delta: number) {
    // 记录当前阅读位置
    const currentChapter = this.chapters[this.currentChapterIndex]
    const currentPageContent = this.pages[this.currentChapterIndex]?.[this.currentPageIndex] || ''
    const currentChapterContent = currentChapter?.content || ''

    // 计算当前阅读的绝对位置（从章节开始的字符数）
    let currentPosition = 0
    for (let i = 0; i < this.currentPageIndex; i++) {
      currentPosition += this.pages[this.currentChapterIndex]?.[i]?.length || 0
    }

    // 调整行间距（范围1.0 - 3.0）
    this.lineSpacing = Math.max(1.0, Math.min(3.0, this.lineSpacing + delta))

    // 重新计算分页
    this.calculatePages()

    // 恢复阅读位置
    if (currentChapter) {
      let newPageIndex = 0
      let accumulatedLength = 0

      for (let i = 0; i < this.pages[this.currentChapterIndex]?.length || 0; i++) {
        const pageContent = this.pages[this.currentChapterIndex]?.[i] || ''
        accumulatedLength += pageContent.length
        if (accumulatedLength > currentPosition) {
          newPageIndex = i
          break
        }
      }

      this.currentPageIndex = newPageIndex
      this.updateCurrentTotalPage()
      this.updateProgress()
    }

    this.saveProgress()
  }

  // 切换主题
  changeTheme(theme: string) {
    this.theme = theme
    this.saveProgress()
  }

  // 获取背景颜色
  getBackgroundColor(): string {
    switch (this.theme) {
      case 'dark':
        return '#1E1E1E'
      case 'sepia':
        return '#F5F5DC'
      default:
        return '#FFFFFF'
    }
  }

  // 获取文字颜色
  getTextColor(): string {
    switch (this.theme) {
      case 'dark':
        return '#E0E0E0'
      case 'sepia':
        return '#333333'
      default:
        return '#333333'
    }
  }

  // 跳转到指定章节
  goToChapter(index: number) {
    this.currentChapterIndex = index
    this.currentPageIndex = 0
    this.updateCurrentTotalPage()
    this.updateProgress()
    this.saveProgress()
    this.showMenu = false
    this.showCatalog = false
  }

  // 处理进度条拖动
  handleProgressChange(value: number) {
    const targetPage = Math.round((value / 100) * this.totalPages)
    this.navigateToPage(targetPage)
  }

  // 导航到指定总页数
  navigateToPage(targetPage: number) {
    let currentPage = 0
    for (let i = 0; i < this.chapters.length; i++) {
      const chapterPages = this.pages[i]?.length || 0
      if (currentPage + chapterPages > targetPage) {
        this.currentChapterIndex = i
        this.currentPageIndex = targetPage - currentPage
        break
      }
      currentPage += chapterPages
    }
    this.updateCurrentTotalPage()
    this.updateProgress()
    this.saveProgress()
  }

  build() {
    if (!this.book) {
      Column() {
        Text('加载失败')
          .fontSize(18)
          .fontColor('#E74C3C')
        Button('返回')
          .onClick(() => router.back())
          .margin({ top: 20 })
      }
      .width('100%')
      .height('100%')
      .onAreaChange((oldValue: Area, newValue: Area) => {
        if (newValue.width !== 0 && newValue.height !== 0) {
          this.screenWidth = newValue.width as number
          this.screenHeight = newValue.height as number
          this.calculatePages()
        }
      })
      .justifyContent(FlexAlign.Center)
    } else if (!this.userSession.isLoggedIn()) {
      Column() {
        Text('请先登录！')
          .fontSize(20)
          .fontColor('#E74C3C')
          .margin({ bottom: 20 })
        Button('返回')
          .onClick(() => router.back())
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#F5F7FA')
    } else {
      Column() {
        // 阅读器主体
        Stack({ alignContent: Alignment.TopStart }) {
          // 内容区域
          Stack() {
            // 背景
            Column()
              .width('100%')
              .height('100%')
              .backgroundColor(this.getBackgroundColor())

            // 章节标题（左上角）已移动到上层，避免被点击区域遮挡


            // 时间（右下角）
            Text(this.currentTime)
              .fontSize(14)
              .fontColor(this.getTextColor())
              .opacity(0.7)
              .position({ bottom: 20, right: 20 })

            // 内容文本
            Column() {
              Text(this.pages[this.currentChapterIndex]?.[this.currentPageIndex] || '')
                .fontSize(this.fontSize)
                .fontColor(this.getTextColor())
                .lineHeight(this.fontSize * this.lineSpacing)
                .textAlign(TextAlign.Start)
                .width('100%')
            }
            .width('100%')
            .height('100%')
            .padding({ left: 20, right: 20, top: 60, bottom: 60 })
            .alignItems(HorizontalAlign.Start)
            .justifyContent(FlexAlign.Start)
          }
          .width('100%')
          .height('100%')

          // 左右点击区域
          Row() {
            // 左半部分 - 上一页
            Column()
              .width('33%')
              .height('100%')
              .onClick(() => this.previousPage())
            // 中间部分 - 显示菜单
            Column()
              .width('34%')
              .height('100%')
              .onClick(() => this.showMenu = !this.showMenu)
            // 右半部分 - 下一页
            Column()
              .width('33%')
              .height('100%')
              .onClick(() => this.nextPage())
          }
          .width('100%')
          .height('100%')

          // 顶部章节标题和返回按钮
          Row() {
            Text('< ')
              .fontSize(this.fontSize * 0.9)
              .fontColor(this.getTextColor())
              .margin({ right: 8 })
              .onClick(() => {
                router.back()
              })
            Text(this.chapters[this.currentChapterIndex]?.title || '')
              .fontSize(this.fontSize * 0.9)
              .fontColor(this.getTextColor())
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .maxLines(1)
              .layoutWeight(1)

            // 书签按钮
            Image(this.isCurrentPageBookmarked() ? $r('app.media.shuqian_selecte') : $r('app.media.shuqian'))
              .width(24)
              .height(24)
              .fillColor(this.isCurrentPageBookmarked() ? '#FF6B6B' : this.getTextColor())
              .onClick(() => this.toggleBookmark())
          }
          .opacity(0.7)
          .position({ top: 20, left: 20 })
          .width('90%')
          .alignItems(VerticalAlign.Center)

          // 底部工具栏 - 参考图片样式
          if (this.showMenu) {
            Column() {
              // 中间控制栏
              Column() {
                // 上一章和下一章按钮
                Row() {
                  Text('上一章')
                    .fontSize(15)
                    .fontColor('#333333')
                    .onClick(() => {
                      if (this.currentChapterIndex > 0) {
                        this.currentChapterIndex--
                        this.currentPageIndex = (this.pages[this.currentChapterIndex]?.length || 1) - 1
                        this.updateCurrentTotalPage()
                        this.updateProgress()
                        this.saveProgress()
                      }
                    })
                  Slider({
                    value: this.progress,
                    min: 0,
                    max: 100,
                    step: 1
                  })
                    .width('50%')
                    .blockColor('#FFFFFF')
                    .trackColor('#D0D0D0')
                    .selectedColor('#FFA726')
                    .onChange((value: number) => {
                      this.handleProgressChange(value)
                    })
                  Text('下一章')
                    .fontSize(15)
                    .fontColor('#333333')
                    .onClick(() => {
                      if (this.currentChapterIndex < this.chapters.length - 1) {
                        this.currentChapterIndex++
                        this.currentPageIndex = 0
                        this.updateCurrentTotalPage()
                        this.updateProgress()
                        this.saveProgress()
                      }
                    })
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })

                // 底部图标按钮栏
                Row() {
                  // 目录
                  Column() {
                    Text('目录')
                      .fontSize(12)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                  }
                  .width('25%')
                  .onClick(() => {
                    this.showCatalog = true
                  })

                  // 夜间
                  Column() {
                    Text('夜间')
                      .fontSize(12)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                  }
                  .width('25%')
                  .onClick(() => {
                    this.changeTheme(this.theme === 'dark' ? 'light' : 'dark')
                  })

                  // 设置
                  Column() {
                    Text('设置')
                      .fontSize(12)
                      .fontColor('#333333')
                      .margin({ top: 4 })
                  }
                  .width('25%')
                  .onClick(() => {
                    this.showSettings = true
                  })

                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceAround)
                .padding({ left: 20, right: 20, top: 12, bottom: 16 })
              }
              .width('100%')
              .backgroundColor('#FFFFFF')
              .position({ bottom: 0 })
            }
            .width('100%')
            .height('100%')
            .backgroundColor('#00000040')
            .onClick(() => {
              this.showMenu = false
              this.showSettings = false
            })
          }

          // 设置面板
          if (this.showSettings) {
            Column() {
              // 顶部栏
              Row() {

                Text('设置')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Center)
                  .fontColor('#333333')
              }
              // 设置内容
              Scroll() {
                Column() {
                  // 字号调节
                  Column() {
                    Row() {
                      Text('字号')
                        .fontSize(15)
                        .fontColor('#333333')
                        .margin({ right: 16 })
                      Button('A-')
                        .width(56)
                        .height(36)
                        .backgroundColor('#F0F0F0')
                        .borderRadius(18)
                        .onClick(() => this.adjustFontSize(-1))
                        .fontSize(14)
                        .fontColor('#333333')
                      Text(this.fontSize.toString())
                        .fontSize(16)
                        .fontColor('#333333')
                        .width(36)
                        .textAlign(TextAlign.Center)
                        .margin({ left: 8, right: 8 })
                      Button('A+')
                        .width(56)
                        .height(36)
                        .backgroundColor('#F0F0F0')
                        .borderRadius(18)
                        .onClick(() => this.adjustFontSize(1))
                        .fontSize(14)
                        .fontColor('#333333')
                      Text('系统字体')
                        .fontSize(14)
                        .fontColor('#333333')
                    }
                    .width('100%')
                    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
                  }

                  //行间距调节
                  Column() {
                    Row() {
                      Text('行间距')
                        .fontSize(15)
                        .fontColor('#333333')
                        .margin({ right: 16 })
                      Button('缩小')
                        .width(56)
                        .height(36)
                        .backgroundColor('#F0F0F0')
                        .borderRadius(18)
                        .onClick(() => this.adjustLineSpacing(-0.1))
                        .fontSize(14)
                        .fontColor('#333333')
                      Text(this.lineSpacing.toFixed(1))
                        .fontSize(16)
                        .fontColor('#333333')
                        .width(36)
                        .textAlign(TextAlign.Center)
                        .margin({ left: 8, right: 8 })
                      Button('放大')
                        .width(56)
                        .height(36)
                        .backgroundColor('#F0F0F0')
                        .borderRadius(18)
                        .onClick(() => this.adjustLineSpacing(0.1))
                        .fontSize(14)
                        .fontColor('#333333')
                      Text('标准')
                        .fontSize(14)
                        .fontColor('#333333')
                    }
                    .width('100%')
                    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
                  }

                  // 颜色切换
                  Column() {
                    Row() {
                      Text('颜色')
                        .fontSize(15)
                        .fontColor('#333333')
                        .margin({ right: 16 })
                      // 白色主题
                      Button()
                        .width(48)
                        .height(48)
                        .borderRadius(24)
                        .backgroundColor('#FFFFFF')
                        .border({
                          width: this.theme === 'light' ? 2 : 1,
                          color: this.theme === 'light' ? '#FF6B6B' : '#E0E0E0'
                        })
                        .onClick(() => this.changeTheme('light'))
                        .margin({ right: 12 })

                      // 护眼主题
                      Button()
                        .width(48)
                        .height(48)
                        .borderRadius(24)
                        .backgroundColor('#F5F5DC')
                        .border({
                          width: this.theme === 'sepia' ? 2 : 1,
                          color: this.theme === 'sepia' ? '#FF6B6B' : '#E0E0E0'
                        })
                        .onClick(() => this.changeTheme('sepia'))
                        .margin({ right: 12 })
                      // 夜间主题
                      Button()
                        .width(48)
                        .height(48)
                        .borderRadius(24)
                        .backgroundColor('#1E1E1E')
                        .border({
                          width: this.theme === 'dark' ? 2 : 1,
                          color: this.theme === 'dark' ? '#FF6B6B' : '#E0E0E0'
                        })
                        .onClick(() => this.changeTheme('dark'))
                    }
                    .width('100%')
                    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
                  }

                }
                .width('100%')
              }
              .width('100%')
              .layoutWeight(1)
            }
            .width('100%')
            .height('25%')
            .backgroundColor('#FFFFFF')
            .position({ bottom: 0 })
            .borderRadius({ topLeft: 16, topRight: 16 })
          }

          // 目录面板
          if (this.showCatalog) {
            Column() {
              // 顶部栏
              Row() {
                Button('返回')
                  .onClick(() => {
                    this.showCatalog = false
                    this.showMenu = false
                  })
                  .margin({ left: 16 })
                  .backgroundColor('transparent')
                  .fontColor('#666666')

                Row() {
                  Column() {
                    Text('目录')
                      .fontSize(16)
                      .fontWeight(this.catalogTabIndex === 0 ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(this.catalogTabIndex === 0 ? '#333333' : '#999999')
                    if (this.catalogTabIndex === 0) {
                      Divider()
                        .color('#FF6B6B')
                        .strokeWidth(2)
                        .width(20)
                        .margin({ top: 4 })
                    }
                  }
                  .onClick(() => this.catalogTabIndex = 0)
                  .padding({ left: 16, right: 16 })
                  .alignItems(HorizontalAlign.Center)

                  Column() {
                    Text('书签')
                      .fontSize(16)
                      .fontWeight(this.catalogTabIndex === 1 ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(this.catalogTabIndex === 1 ? '#333333' : '#999999')
                    if (this.catalogTabIndex === 1) {
                      Divider()
                        .color('#FF6B6B')
                        .strokeWidth(2)
                        .width(20)
                        .margin({ top: 4 })
                    }
                  }
                  .onClick(() => this.catalogTabIndex = 1)
                  .padding({ left: 16, right: 16 })
                  .alignItems(HorizontalAlign.Center)
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)

                //占位
                Blank()
                  .width(60)
                  .margin({ right: 16 })
              }
              .width('100%')
              .height(56)
              .backgroundColor('#FFFFFF')
              .alignItems(VerticalAlign.Center)
              .border({ width: { bottom: 1 }, color: '#F0F0F0' })

              // 内容区域
              if (this.catalogTabIndex === 0) {
                // 目录内容
                Scroll() {
                  Column() {
                    // 书籍信息
                    Row() {
                      Image(this.book?.img)
                        .width(60)
                        .height(80)
                        .borderRadius(4)
                        .margin({ left: 16, right: 16 })
                        .objectFit(ImageFit.Cover)
                        .shadow({ radius: 4, color: '#00000020', offsetX: 0, offsetY: 2 })

                      Column() {
                        Text(this.book?.name || '')
                          .fontSize(16)
                          .fontColor('#333333')
                          .fontWeight(FontWeight.Bold)
                          .margin({ bottom: 4 })
                        Text(`共${this.chapters.length}章`)
                          .fontSize(14)
                          .fontColor('#999999')
                      }
                      .layoutWeight(1)
                      .alignItems(HorizontalAlign.Start)
                    }
                    .width('100%')
                    .padding({ top: 16, bottom: 16 })

                    Divider()
                      .color('#F0F0F0')
                      .height(1)

                    // 章节列表
                    ForEach(this.chapters, (chapter: Chapter, index: number) => {
                      Column() {
                        Row() {
                          Text(chapter.title)
                            .fontSize(15)
                            .fontColor(index === this.currentChapterIndex ? '#FF6B6B' : '#333333')
                            .layoutWeight(1)
                          if (index === this.currentChapterIndex) {
                            Text(`读到${Math.round((this.currentPageIndex + 1) / (this.pages[this.currentChapterIndex]?.length || 1) * 100)}%`)
                              .fontSize(13)
                              .fontColor('#FF6B6B')
                          }
                        }
                        .width('100%')
                        .padding({ top: 12, bottom: 12, left: 16, right: 16 })
                        .onClick(() => this.goToChapter(index))
                        if (index < this.chapters.length - 1) {
                          Divider()
                            .color('#F0F0F0')
                            .height(1)
                            .margin({ left: 16, right: 16 })
                        }
                      }
                    })
                  }
                  .width('100%')
                }
                .width('100%')
                .layoutWeight(1)
              } else {
                // 书签列表
                if (this.bookmarks.length === 0) {
                  Column() {
                    Image($r('app.media.shuqian'))
                      .width(64)
                      .height(64)
                      .fillColor('#EEEEEE')
                      .margin({ bottom: 16 })
                    Text('暂无书签')
                      .fontSize(15)
                      .fontColor('#999999')
                    Text('点击阅读页右上角的书签图标添加')
                      .fontSize(13)
                      .fontColor('#CCCCCC')
                      .margin({ top: 8 })
                  }
                  .width('100%')
                  .height('100%')
                  .justifyContent(FlexAlign.Center)
                } else {
                  List() {
                    ForEach(this.bookmarks, (bookmark: Bookmark, index: number) => {
                      ListItem() {
                        Row() {
                          Column() {
                            Text(bookmark.title)
                              .fontSize(15)
                              .fontColor('#333333')
                              .maxLines(1)
                              .textOverflow({ overflow: TextOverflow.Ellipsis })
                              .width('100%')
                              .margin({ bottom: 3 })
                              .fontWeight(FontWeight.Medium)
                            Text(bookmark.content)
                              .fontSize(13)
                              .fontColor('#666666')
                              .maxLines(2)
                              .textOverflow({ overflow: TextOverflow.Ellipsis })
                              .width('100%')
                              .margin({ bottom: 3 })
                              .lineHeight(18)
                            Text(this.formatTimestamp(bookmark.timestamp))
                              .fontSize(11)
                              .fontColor('#999999')
                          }
                          .layoutWeight(1)
                          .alignItems(HorizontalAlign.Start)
                          .onClick(() => this.jumpToBookmark(bookmark))

                          // 删除书签
                          Column() {
                            Image($r('app.media.shanchu'))
                              .width(20)
                              .height(20)
                              .fillColor('#999999')
                          }
                          .width(40)
                          .height('100%')
                          .justifyContent(FlexAlign.Center)
                          .alignItems(HorizontalAlign.End)
                          .onClick(() => {
                            this.deleteBookmark(bookmark.id)
                          })
                        }
                        .width('100%')
                        .height("20%")
                        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                        .backgroundColor('#FFFFFF')
                      }
                    }, (bookmark: Bookmark) => bookmark.id)
                  }
                  .width('100%')
                  .layoutWeight(1)
                  .divider({ strokeWidth: 1, color: '#F0F0F0', startMargin: 16, endMargin: 16 })
                }
              }
            }
            .width('100%')
            .height('70%')
            .backgroundColor('#FFFFFF')
            .position({ bottom: 0 })
            .borderRadius({ topLeft: 16, topRight: 16 })
          }
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height('100%')
      .onAreaChange((oldValue: Area, newValue: Area) => {
        if (newValue.width !== 0 && newValue.height !== 0) {
          this.screenWidth = newValue.width as number
          this.screenHeight = newValue.height as number
          this.calculatePages()
        }
      })
    }
  }
}
