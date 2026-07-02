import relationalStore from '@ohos.data.relationalStore'

interface BookData {
  name: string
  zuozhe: string
  chubanshe: string
  jianjie: string
  img_resource: string
  book_index: number
  category: string
}

interface BookContentData {
  bookName: string
  chapters: string[]
  content: string[]
}

export class DatabaseManager {
  private static instance: DatabaseManager
  private store: relationalStore.RdbStore | undefined
  private readonly STORE_CONFIG: relationalStore.StoreConfig = {
    name: 'Application Data.db',
    securityLevel: relationalStore.SecurityLevel.S1
  }

  private constructor() {}

  public static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager()
    }
    return DatabaseManager.instance
  }

  // 初始化数据库
  public async initDatabase(context: Context): Promise<boolean> {
    try {
      this.store = await relationalStore.getRdbStore(context, this.STORE_CONFIG)
      await this.createTables()
      await this.initBooksData()
      console.info('数据库初始化成功')
      return true
    } catch (error) {
      console.error('数据库初始化失败:', error)
      return false
    }
  }

  // 创建所有表
  private async createTables(): Promise<void> {
    if (!this.store) {
      throw new Error('数据库未初始化')
    }

    // 创建用户表
    const createUserTableSql = `
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s', 'now')),
        signature TEXT DEFAULT '',
        avatar TEXT DEFAULT ''
      )
    `

    // 创建收藏表
    const createFavoriteTableSql = `
      CREATE TABLE IF NOT EXISTS favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        book_index INTEGER NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s', 'now')),
        FOREIGN KEY (user_id) REFERENCES users (id),
        UNIQUE (user_id, book_index)
      )
    `

    // 创建书架记录表
    const createBorrowTableSql = `
      CREATE TABLE IF NOT EXISTS borrows (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        book_index INTEGER NOT NULL,
        borrow_date INTEGER DEFAULT (strftime('%s', 'now')),
        return_date INTEGER DEFAULT NULL,
        status INTEGER DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    `

    // 创建书籍表
    const createBookTableSql = `
      CREATE TABLE IF NOT EXISTS books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        zuozhe TEXT NOT NULL,
        chubanshe TEXT NOT NULL,
        jianjie TEXT NOT NULL,
        img_resource TEXT NOT NULL,
        book_index INTEGER UNIQUE NOT NULL,
        category TEXT DEFAULT ''
      )
    `

    // 创建书籍内容表
    const createBookContentTableSql = `
      CREATE TABLE IF NOT EXISTS book_contents (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        book_name TEXT NOT NULL,
        chapter_index INTEGER NOT NULL,
        chapter_title TEXT NOT NULL,
        chapter_content TEXT NOT NULL,
        UNIQUE (book_name, chapter_index)
      )
    `

    // 创建签到表
    const createCheckInTableSql = `
      CREATE TABLE IF NOT EXISTS check_ins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        check_in_date TEXT NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s', 'now')),
        FOREIGN KEY (user_id) REFERENCES users (id),
        UNIQUE (user_id, check_in_date)
      )
    `

    try {
      await this.store.executeSql(createUserTableSql)
      await this.store.executeSql(createFavoriteTableSql)
      await this.store.executeSql(createBorrowTableSql)
      await this.store.executeSql(createBookTableSql)
      await this.store.executeSql(createBookContentTableSql)
      await this.store.executeSql(createCheckInTableSql)
      
      // 为users表添加新字段（如果不存在）
      try {
        await this.store.executeSql('ALTER TABLE users ADD COLUMN signature TEXT DEFAULT \'\'')
      } catch (e) {
        console.info('signature字段可能已存在，跳过添加')
      }
      
      try {
        await this.store.executeSql('ALTER TABLE users ADD COLUMN avatar TEXT DEFAULT \'\'')
      } catch (e) {
        console.info('avatar字段可能已存在，跳过添加')
      }

      try {
        await this.store.executeSql('ALTER TABLE books ADD COLUMN category TEXT DEFAULT \'\'')
      } catch (e) {
        console.info('category字段可能已存在，跳过添加')
      }
      
      console.info('所有表创建/更新成功')
    } catch (error) {
      console.error('创建/更新表失败:', error)
    }
  }

  // 初始化书籍数据
  private async initBooksData(): Promise<void> {
    if (!this.store) {
      throw new Error('数据库未初始化')
    }

    try {
      // 清空旧数据
      const deleteBookPredicates = new relationalStore.RdbPredicates('books')
      await this.store.delete(deleteBookPredicates)
      
      const deleteContentPredicates = new relationalStore.RdbPredicates('book_contents')
      await this.store.delete(deleteContentPredicates)
      
      console.info('已清空旧数据，开始重新初始化')

      const booksData: BookData[] = [
        {
          name: '活着',
          zuozhe: '余华',
          chubanshe: '作家出版社',
          jianjie: '通过普通农民福贵的悲惨人生，展现中国社会变迁下生命的坚韧与希望。',
          img_resource: 'app.media.huozhe',
          book_index: 0,
          category: '文学小说'
        },
        {
          name: '三体',
          zuozhe: '刘慈欣',
          chubanshe: '重庆出版社',
          jianjie: '科幻巨著描述人类与三体文明的星际博弈，探讨宇宙文明生存法则。',
          img_resource: 'app.media.santi',
          book_index: 1,
          category: '科幻小说'
        },
        {
          name: '平凡的世界',
          zuozhe: '路遥',
          chubanshe: '北京十月文艺出版社',
          jianjie: '全景式展现中国当代城乡社会生活的现实主义力作。',
          img_resource: 'app.media.pingfan',
          book_index: 2,
          category: '文学小说'
        },
        {
          name: '红楼梦',
          zuozhe: '曹雪芹',
          chubanshe: '人民文学出版社',
          jianjie: '中国古典文学巅峰之作，描绘封建大家族荣辱兴衰的史诗画卷。',
          img_resource: 'app.media.honglou',
          book_index: 3,
          category: '古典名著'
        },
        {
          name: '许三观卖血记',
          zuozhe: '余华',
          chubanshe: '作家出版社',
          jianjie: '以小人物许三观卖血求生的经历，展现特殊年代的人性光辉。',
          img_resource: 'app.media.xvsan',
          book_index: 4,
          category: '文学小说'
        },
        {
          name: '明朝那些事儿',
          zuozhe: '当年明月',
          chubanshe: '中国友谊出版公司',
          jianjie: '通俗幽默讲述明朝三百年兴衰的历史普及读物。',
          img_resource: 'app.media.mingchao',
          book_index: 5,
          category: '历史传记'
        },
        {
          name: '新书',
          zuozhe: '当年明月',
          chubanshe: '中国友谊出版公司',
          jianjie: '通俗幽默讲述明朝三百年兴衰的历史普及读物。',
          img_resource: 'app.media.xvsan',
          book_index: 6,
          category: '历史传记'
        },
        {
          name: '新书2',
          zuozhe: '曹雪芹',
          chubanshe: '人民文学出版社',
          jianjie: '中国古典文学巅峰之作，描绘封建大家族荣辱兴衰的史诗画卷。',
          img_resource: 'app.media.honglou',
          book_index: 7,
          category: '古典名著'
        }
      ]

      for (const book of booksData) {
        const valueBucket: relationalStore.ValuesBucket = {
          name: book.name,
          zuozhe: book.zuozhe,
          chubanshe: book.chubanshe,
          jianjie: book.jianjie,
          img_resource: book.img_resource,
          book_index: book.book_index,
          category: book.category
        }
        await this.store.insert('books', valueBucket)
      }

      const bookContentsData: BookContentData[] = [
        {
          bookName: '活着',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n中国，1967年。\n\n“红色联合”对“四·二八兵团”总部大楼的攻击已持续了两天，他们的旗帜在大楼周围躁动地飘扬着，仿佛渴望干柴的火种。“红色联合”的指挥官心急如焚，他并不惧怕大楼的守卫者，那二百多名“四·二八”战士，与诞生于l966年初、经历过大检阅和大串联的“红色联合”相比要稚嫩许多。他怕的是大楼中那十几个大铁炉子，里面塞满了烈性炸药，用电雷管串联起来，他看不到它们，但能感觉到它们磁石般的存在，开关一合，玉石俱焚，而“四·二八”的那些小红卫兵们是有这个精神力量的。比起已经在风雨中成熟了许多的第一代红卫兵，新生的造反派们像火炭上的狼群，除了疯狂还是疯狂。\n\n大楼顶上出现了一个娇小的身影，那个美丽的女孩子挥动着一面“四·二八”的大旗，她的出现立刻招来了一阵杂乱的枪声，射击的武器五花八门，有陈旧的美式卡宾枪、捷克式机枪和三八大盖，也有崭新的制式步枪和冲锋枪——后者是在“八月社论”发表之后从军队中偷抢来的（注：1967年8月《红旗》杂志发表“揪军内一小撮”的社论，使冲击军区、抢夺军队枪支弹药的事件愈演愈烈，全国范围的武斗也进入高·潮。）——连同那些梭标和大刀等冷兵器，构成了一部浓缩的近现代史……“四·二八”的人在前面多次玩过这个游戏，在楼顶上站出来的人，除了挥舞旗帜外，有时还用喇叭筒喊口号或向下撒传单，每次他们都能在弹雨中全身而退，为自己挣到了崇高的荣誉。这次出来的女孩儿显然也相信自己还有那样的幸运她挥舞着战旗，挥动着自己燃烧的青春，敌人将在这火焰中化为灰烬，理想世界明天就会在她那沸腾的热血中诞生……她陶醉在这鲜红灿烂的梦幻中，直到被一颗步枪子弹洞穿了胸膛，十五岁少女的胸膛是那么柔嫩，那颗子弹穿过后基本上没有减速，在她身后的空中发出一声啾鸣。年轻的红卫兵同她的旗帜一起从楼顶落下，她那轻盈的身体落得甚至比旗帜还慢，仿佛小鸟眷恋着天空。\n\n“红色联合”的战士们欢呼起来，几个人冲到楼下，掀开四．二八的旗帜，抬起下面纤小的遗体，作为一个战利品炫耀地举了一段，然后将她高高地扔向大院的铁门，铁门上带尖的金属栅条大部分在武斗初期就被抽走当梭标了，剩下的两条正好挂住了她，那一瞬间，生命似乎又回到了那个柔软的躯体。红色联合的红卫兵们退后一段距离，将那个挂在高处的躯体当靶子练习射击，密集的子弹对她来说已柔和如雨，不再带来任何感觉，她那春藤般的手臂不时轻挥一下，仿佛拂去落在身上的雨滴，直到那颗年轻的头颅被打掉了一半，仅剩的一只美丽的眼睛仍然凝视着一九六七年的蓝天，目光中没有痛苦，只有凝固的激情和渴望。\n\n其实，比起另外一些人来，她还是幸运的，至少是在为理想献身的壮丽激情中死去。\n\n这样的热点遍布整座城市，像无数并行运算的CPU，将“文革大革命”联为一个整体。疯狂如同无形的洪水，将城市淹没其中并渗透到每一个细微的角落和缝隙。\n\n在城市边缘的那所著名大学的操场上，一场几千人参加的批斗会已经进行了近两个小时。在这个派别林立的年代，任何一处都有错综复杂的对立派别在格斗。在校园中，红卫兵、文革工作组、工宣队和军宣队，相互之间都在爆发尖锐的冲突，而每种派别的内部又时时分化出新的对立派系，捍卫着各自不同的背景和纲领，爆发更为残酷的较量。但这次被批斗的反动学术权威，却是任何一方均无异议的斗争目标，他们也只能同时承受来自各方的残酷打击。\n\n与其他的牛鬼蛇神相比，反动学术权威有他们的特点：当打击最初到来时，他们的表现往往是高傲而顽固的，这也是他们伤亡率最高的阶段；在首都，四十天的时间里就有一千七百多名批斗对象被活活打死，更多的人选择了更快捷的路径来逃避疯狂，老舍、吴晗、葛伯赞、傅雷、赵九章、以群、闻捷、海默等，都自己结束了他们那曾经让人肃然起敬的生命。\n\n从这一阶段幸存下来的人，在持续的残酷打击下渐渐麻木，这是一种自我保护的精神外壳，使他们避免最后的崩溃。他们在批斗会上常常进入半睡眠状态，只有一声恫吓才能使其惊醒过来，机械地重复那已说过无数遍的认罪词；然后，他们中的一部分人便进入了第三阶段，旷日持久的批判将鲜明的政治图像如水银般注入了他们的意识，将他们那由知识和理性构筑的思想大厦彻底摧毁，他们真的相信自己有罪，真的看到了自己对伟大事业构成的损害，并为此痛哭流涕，他们的忏悔往往比那此非知识分子的牛鬼蛇神要深刻得多，也真诚得多；而对于红卫兵来说，进入后两个阶段的批判对象是最乏味的，只有处于第一阶段的牛鬼蛇神才能对他们那早已过度兴奋的神经产生有效的刺激，如同斗牛士手上的红布，但这样的对象越来越少了，在这所大学中可能只剩下一个，他由于自己的珍稀而被留到批判大会最后出场。\n\n叶哲泰从文革开始一直活到了现在，并且一直处于第一阶段，他不认罪，不自杀，也不麻木。当这位物理学教授走上批判台时，他那神情分明在说：让我背负的十字架更沉重一些吧！红卫兵们让他负担的东西确实很重，但不是十字架。别的批判对象戴的高帽子都是用竹条扎的框架，而他戴的这顶却是用一指粗的钢筋焊成的，还有他挂在胸前的那块牌子，也不是别人挂的木板，而是从实验室的一个烤箱上拆下的铁门，上面用黑色醒目地写着他的名字，并沿对角线画上了一个红色的大叉。\n\n押送叶哲泰上台的红卫兵比别的批判对象多了一倍，有六人，两男四女。两个男青年步伐稳健有力，一副成熟的青年布尔什维克形象，他们都是物理系理论物理专业大四年级的，叶哲泰曾是他们的老师；那四名女孩子要年轻得多，都是大学附中的初二学生，这些穿着军装扎着武装带的小战士挟带着逼人的青春活力，像四团绿色的火焰包围着叶哲泰。叶哲泰的出现使下面的人群兴奋起来，刚才已有些乏力的口号声又像新一轮海潮般重新高昂起来，淹没了一切。\n\n耐心地等口号声平息下去后，台上两名男红卫兵中的一人转向批判对象：“叶哲泰，你精通各种力学，应该看到自己正在抗拒的这股伟大的合力是多么强大，顽固下去是死路一条！今天继续上次大会的议程，废话就不多说了。老实回答下面的问题：在六二至六五届的基础课中，你是不是擅自加入了大量的相对论内容？！”。',
            '第二章 发展\n永远永远永远永远',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '三体',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n中国，1967年。\n\n“红色联合”对“四·二八兵团”总部大楼的攻击已持续了两天，他们的旗帜在大楼周围躁动地飘扬着，仿佛渴望干柴的火种。“红色联合”的指挥官心急如焚，他并不惧怕大楼的守卫者，那二百多名“四·二八”战士，与诞生于l966年初、经历过大检阅和大串联的“红色联合”相比要稚嫩许多。他怕的是大楼中那十几个大铁炉子，里面塞满了烈性炸药，用电雷管串联起来，他看不到它们，但能感觉到它们磁石般的存在，开关一合，玉石俱焚，而“四·二八”的那些小红卫兵们是有这个精神力量的。比起已经在风雨中成熟了许多的第一代红卫兵，新生的造反派们像火炭上的狼群，除了疯狂还是疯狂。\n\n大楼顶上出现了一个娇小的身影，那个美丽的女孩子挥动着一面“四·二八”的大旗，她的出现立刻招来了一阵杂乱的枪声，射击的武器五花八门，有陈旧的美式卡宾枪、捷克式机枪和三八大盖，也有崭新的制式步枪和冲锋枪——后者是在“八月社论”发表之后从军队中偷抢来的（注：1967年8月《红旗》杂志发表“揪军内一小撮”的社论，使冲击军区、抢夺军队枪支弹药的事件愈演愈烈，全国范围的武斗也进入高·潮。）——连同那些梭标和大刀等冷兵器，构成了一部浓缩的近现代史……“四·二八”的人在前面多次玩过这个游戏，在楼顶上站出来的人，除了挥舞旗帜外，有时还用喇叭筒喊口号或向下撒传单，每次他们都能在弹雨中全身而退，为自己挣到了崇高的荣誉。这次出来的女孩儿显然也相信自己还有那样的幸运她挥舞着战旗，挥动着自己燃烧的青春，敌人将在这火焰中化为灰烬，理想世界明天就会在她那沸腾的热血中诞生……她陶醉在这鲜红灿烂的梦幻中，直到被一颗步枪子弹洞穿了胸膛，十五岁少女的胸膛是那么柔嫩，那颗子弹穿过后基本上没有减速，在她身后的空中发出一声啾鸣。年轻的红卫兵同她的旗帜一起从楼顶落下，她那轻盈的身体落得甚至比旗帜还慢，仿佛小鸟眷恋着天空。\n\n“红色联合”的战士们欢呼起来，几个人冲到楼下，掀开四．二八的旗帜，抬起下面纤小的遗体，作为一个战利品炫耀地举了一段，然后将她高高地扔向大院的铁门，铁门上带尖的金属栅条大部分在武斗初期就被抽走当梭标了，剩下的两条正好挂住了她，那一瞬间，生命似乎又回到了那个柔软的躯体。红色联合的红卫兵们退后一段距离，将那个挂在高处的躯体当靶子练习射击，密集的子弹对她来说已柔和如雨，不再带来任何感觉，她那春藤般的手臂不时轻挥一下，仿佛拂去落在身上的雨滴，直到那颗年轻的头颅被打掉了一半，仅剩的一只美丽的眼睛仍然凝视着一九六七年的蓝天，目光中没有痛苦，只有凝固的激情和渴望。\n\n其实，比起另外一些人来，她还是幸运的，至少是在为理想献身的壮丽激情中死去。\n\n这样的热点遍布整座城市，像无数并行运算的CPU，将“文革大革命”联为一个整体。疯狂如同无形的洪水，将城市淹没其中并渗透到每一个细微的角落和缝隙。\n\n在城市边缘的那所著名大学的操场上，一场几千人参加的批斗会已经进行了近两个小时。在这个派别林立的年代，任何一处都有错综复杂的对立派别在格斗。在校园中，红卫兵、文革工作组、工宣队和军宣队，相互之间都在爆发尖锐的冲突，而每种派别的内部又时时分化出新的对立派系，捍卫着各自不同的背景和纲领，爆发更为残酷的较量。但这次被批斗的反动学术权威，却是任何一方均无异议的斗争目标，他们也只能同时承受来自各方的残酷打击。\n\n与其他的牛鬼蛇神相比，反动学术权威有他们的特点：当打击最初到来时，他们的表现往往是高傲而顽固的，这也是他们伤亡率最高的阶段；在首都，四十天的时间里就有一千七百多名批斗对象被活活打死，更多的人选择了更快捷的路径来逃避疯狂，老舍、吴晗、葛伯赞、傅雷、赵九章、以群、闻捷、海默等，都自己结束了他们那曾经让人肃然起敬的生命。\n\n从这一阶段幸存下来的人，在持续的残酷打击下渐渐麻木，这是一种自我保护的精神外壳，使他们避免最后的崩溃。他们在批斗会上常常进入半睡眠状态，只有一声恫吓才能使其惊醒过来，机械地重复那已说过无数遍的认罪词；然后，他们中的一部分人便进入了第三阶段，旷日持久的批判将鲜明的政治图像如水银般注入了他们的意识，将他们那由知识和理性构筑的思想大厦彻底摧毁，他们真的相信自己有罪，真的看到了自己对伟大事业构成的损害，并为此痛哭流涕，他们的忏悔往往比那此非知识分子的牛鬼蛇神要深刻得多，也真诚得多；而对于红卫兵来说，进入后两个阶段的批判对象是最乏味的，只有处于第一阶段的牛鬼蛇神才能对他们那早已过度兴奋的神经产生有效的刺激，如同斗牛士手上的红布，但这样的对象越来越少了，在这所大学中可能只剩下一个，他由于自己的珍稀而被留到批判大会最后出场。\n\n叶哲泰从文革开始一直活到了现在，并且一直处于第一阶段，他不认罪，不自杀，也不麻木。当这位物理学教授走上批判台时，他那神情分明在说：让我背负的十字架更沉重一些吧！红卫兵们让他负担的东西确实很重，但不是十字架。别的批判对象戴的高帽子都是用竹条扎的框架，而他戴的这顶却是用一指粗的钢筋焊成的，还有他挂在胸前的那块牌子，也不是别人挂的木板，而是从实验室的一个烤箱上拆下的铁门，上面用黑色醒目地写着他的名字，并沿对角线画上了一个红色的大叉。\n\n押送叶哲泰上台的红卫兵比别的批判对象多了一倍，有六人，两男四女。两个男青年步伐稳健有力，一副成熟的青年布尔什维克形象，他们都是物理系理论物理专业大四年级的，叶哲泰曾是他们的老师；那四名女孩子要年轻得多，都是大学附中的初二学生，这些穿着军装扎着武装带的小战士挟带着逼人的青春活力，像四团绿色的火焰包围着叶哲泰。叶哲泰的出现使下面的人群兴奋起来，刚才已有些乏力的口号声又像新一轮海潮般重新高昂起来，淹没了一切。\n\n耐心地等口号声平息下去后，台上两名男红卫兵中的一人转向批判对象：“叶哲泰，你精通各种力学，应该看到自己正在抗拒的这股伟大的合力是多么强大，顽固下去是死路一条！今天继续上次大会的议程，废话就不多说了。老实回答下面的问题：在六二至六五届的基础课中，你是不是擅自加入了大量的相对论内容？！”。',
            '第二章 发展\n这是第二章的内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '平凡的世界',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是第二章的内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '红楼梦',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局',
            '第5章 结局',
            '第6章 结局',
            '第7章 结局'
          ],
          content: [
            '第一章 开始\n这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是第二章的内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第5章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第6章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第7章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '许三观卖血记',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是第二章的内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '明朝那些事儿',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n这是第一章的内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是第二章的内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是第三章的内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是第四章的内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '新书',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n这是《新书》的第一章内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是《新书》的第二章内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是《新书》的第三章内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是《新书》的第四章内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。'
          ]
        },
        {
          bookName: '新书2',
          chapters: [
            '第一章 开始',
            '第二章 发展',
            '第三章 高潮',
            '第四章 结局'
          ],
          content: [
            '第一章 开始\n这是《新书2》的第一章内容，讲述了故事的开始。这里是一些模拟的文字，用来填充页面。',
            '第二章 发展\n这是《新书2》的第二章内容，讲述了故事的发展。这里是一些模拟的文字，用来填充页面。',
            '第三章 高潮\n这是《新书2》的第三章内容，讲述了故事的高潮。这里是一些模拟的文字，用来填充页面。',
            '第四章 结局\n这是《新书2》的第四章内容，讲述了故事的结局。这里是一些模拟的文字，用来填充页面。'
          ]
        }
      ]

      for (const bookContent of bookContentsData) {
        const chapterCount = Math.min(bookContent.chapters.length, bookContent.content.length)
        for (let i = 0; i < chapterCount; i++) {
          const valueBucket: relationalStore.ValuesBucket = {
            book_name: bookContent.bookName,
            chapter_index: i,
            chapter_title: bookContent.chapters[i],
            chapter_content: bookContent.content[i]
          }
          await this.store.insert('book_contents', valueBucket)
        }
        if (bookContent.chapters.length !== bookContent.content.length) {
          console.warn(`书籍 ${bookContent.bookName} 的章节数 (${bookContent.chapters.length}) 与内容数 (${bookContent.content.length}) 不匹配，已插入 ${chapterCount} 章`)
        }
      }

      console.info('书籍数据初始化完成')
    } catch (error) {
      console.error('初始化书籍数据失败:', error)
    }
  }

  // 获取数据库实例
  public getStore(): relationalStore.RdbStore {
    if (!this.store) {
      throw new Error('数据库未初始化，请先调用 initDatabase')
    }
    return this.store
  }

  // 关闭数据库
  public async closeDatabase(): Promise<void> {
    if (this.store) {
      this.store = undefined
      console.info('数据库已关闭')
    }
  }
} 