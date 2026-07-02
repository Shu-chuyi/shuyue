import relationalStore from '@ohos.data.relationalStore'
import { DatabaseManager } from './DatabaseManager'

export interface Book {
  id?: number
  name: string
  zuozhe: string
  chubanshe: string
  jianjie: string
  img: Resource
  book_index: number
  category?: string
}

export class BookTable {
  private static instance: BookTable
  
  private constructor() {}

  public static getInstance(): BookTable {
    if (!BookTable.instance) {
      BookTable.instance = new BookTable()
    }
    return BookTable.instance
  }

  private parseImgResource(resourceStr: string): Resource {
    if (resourceStr === 'app.media.huozhe') return $r('app.media.huozhe')
    if (resourceStr === 'app.media.santi') return $r('app.media.santi')
    if (resourceStr === 'app.media.pingfan') return $r('app.media.pingfan')
    if (resourceStr === 'app.media.honglou') return $r('app.media.honglou')
    if (resourceStr === 'app.media.xvsan') return $r('app.media.xvsan')
    if (resourceStr === 'app.media.mingchao') return $r('app.media.mingchao')
    return $r('app.media.mingchao')
  }

  public async getAllBooks(): Promise<Book[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('books')
      predicates.orderByAsc('book_index')

      const resultSet = await store.query(predicates)
      
      const books: Book[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const book: Book = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            name: resultSet.getString(resultSet.getColumnIndex('name')),
            zuozhe: resultSet.getString(resultSet.getColumnIndex('zuozhe')),
            chubanshe: resultSet.getString(resultSet.getColumnIndex('chubanshe')),
            jianjie: resultSet.getString(resultSet.getColumnIndex('jianjie')),
            img: this.parseImgResource(resultSet.getString(resultSet.getColumnIndex('img_resource'))),
            book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
            category: resultSet.getString(resultSet.getColumnIndex('category'))
          }
          books.push(book)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return books
    } catch (error) {
      console.error('获取所有书籍失败:', error)
      return []
    }
  }

  public async getCategories(): Promise<string[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('books')

      const resultSet = await store.query(predicates, ['category'])
      
      const categories: string[] = []
      const categorySet = new Set<string>()
      
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const category = resultSet.getString(resultSet.getColumnIndex('category'))
          if (category && category.trim() !== '' && !categorySet.has(category)) {
            categorySet.add(category)
            categories.push(category)
          }
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return categories
    } catch (error) {
      console.error('获取分类列表失败:', error)
      return []
    }
  }

  public async getBooksByCategory(category: string): Promise<Book[]> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('books')
      predicates.equalTo('category', category)
      predicates.orderByAsc('book_index')

      const resultSet = await store.query(predicates)
      
      const books: Book[] = []
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        do {
          const book: Book = {
            id: resultSet.getLong(resultSet.getColumnIndex('id')),
            name: resultSet.getString(resultSet.getColumnIndex('name')),
            zuozhe: resultSet.getString(resultSet.getColumnIndex('zuozhe')),
            chubanshe: resultSet.getString(resultSet.getColumnIndex('chubanshe')),
            jianjie: resultSet.getString(resultSet.getColumnIndex('jianjie')),
            img: this.parseImgResource(resultSet.getString(resultSet.getColumnIndex('img_resource'))),
            book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
            category: resultSet.getString(resultSet.getColumnIndex('category'))
          }
          books.push(book)
        } while (resultSet.goToNextRow())
      }
      resultSet.close()
      
      return books
    } catch (error) {
      console.error('按分类获取书籍失败:', error)
      return []
    }
  }

  public async getBookByIndex(bookIndex: number): Promise<Book | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('books')
      predicates.equalTo('book_index', bookIndex)

      const resultSet = await store.query(predicates)
      
      let book: Book | null = null
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        book = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('name')),
          zuozhe: resultSet.getString(resultSet.getColumnIndex('zuozhe')),
          chubanshe: resultSet.getString(resultSet.getColumnIndex('chubanshe')),
          jianjie: resultSet.getString(resultSet.getColumnIndex('jianjie')),
          img: this.parseImgResource(resultSet.getString(resultSet.getColumnIndex('img_resource'))),
          book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
          category: resultSet.getString(resultSet.getColumnIndex('category'))
        }
      }
      resultSet.close()
      
      return book
    } catch (error) {
      console.error('获取书籍失败:', error)
      return null
    }
  }

  public async getBookByName(bookName: string): Promise<Book | null> {
    try {
      const store = DatabaseManager.getInstance().getStore()
      
      const predicates = new relationalStore.RdbPredicates('books')
      predicates.equalTo('name', bookName)

      const resultSet = await store.query(predicates)
      
      let book: Book | null = null
      if (resultSet.rowCount > 0) {
        resultSet.goToFirstRow()
        book = {
          id: resultSet.getLong(resultSet.getColumnIndex('id')),
          name: resultSet.getString(resultSet.getColumnIndex('name')),
          zuozhe: resultSet.getString(resultSet.getColumnIndex('zuozhe')),
          chubanshe: resultSet.getString(resultSet.getColumnIndex('chubanshe')),
          jianjie: resultSet.getString(resultSet.getColumnIndex('jianjie')),
          img: this.parseImgResource(resultSet.getString(resultSet.getColumnIndex('img_resource'))),
          book_index: resultSet.getLong(resultSet.getColumnIndex('book_index')),
          category: resultSet.getString(resultSet.getColumnIndex('category'))
        }
      }
      resultSet.close()
      
      return book
    } catch (error) {
      console.error('获取书籍失败:', error)
      return null
    }
  }

  public async getBookIndexByName(bookName: string): Promise<number> {
    try {
      const book = await this.getBookByName(bookName)
      return book ? book.book_index : -1
    } catch (error) {
      console.error('获取书籍索引失败:', error)
      return -1
    }
  }
}
