import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface Chapter {
  title: string
  content: string
}

export interface BookContent {
  bookName: string
  chapters: Chapter[]
}

export class BookContentTable {
  private static instance: BookContentTable
  
  private constructor() {}

  public static getInstance(): BookContentTable {
    if (!BookContentTable.instance) {
      BookContentTable.instance = new BookContentTable()
    }
    return BookContentTable.instance
  }

  public async getBookContent(bookName: string): Promise<BookContent | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('book_contents')
      predicates.equalTo('book_name', bookName)
      predicates.orderByAsc('chapter_index')

      const resultSet = await store.query(predicates)
      
      let bookContent: BookContent | null = null
      if (resultSet.rowCount > 0) {
        const chapters: Chapter[] = []
        resultSet.goToFirstRow()
        do {
          chapters.push({
            title: resultSet.getString(resultSet.getColumnIndex('chapter_title')),
            content: resultSet.getString(resultSet.getColumnIndex('chapter_content'))
          })
        } while (resultSet.goToNextRow())
        
        bookContent = {
          bookName: bookName,
          chapters: chapters
        }
      }
      resultSet.close()
      
      return bookContent
    } catch (error) {
      console.error('获取书籍内容失败:', error)
      return null
    }
  }
}
