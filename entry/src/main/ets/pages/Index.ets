import Home from '../views/Home'
import Shujia from '../views/Shujia'
import Wode from '../views/Wode'
import Fenlei from '../views/Fenlei'
import Qiandao from '../views/Qiandao'

@Entry
@Component
struct Index {
  @State currentIndex: number = 0
  @State refreshWode: number = 0

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, index: this.currentIndex }) {
        // 书城
        TabContent() {
          Home()
        }
        .tabBar(this.TabBuilder('书城', 0, $r('app.media.home'), $r('app.media.home')))

        // 分类
        TabContent() {
          Fenlei()
        }
        .tabBar(this.TabBuilder('分类', 1, $r('app.media.fenlei'), $r('app.media.fenlei')))

        // 签到
        TabContent() {
          Qiandao()
        }
        .tabBar(this.TabBuilder('签到', 2, $r('app.media.qiandao'), $r('app.media.qiandao')))

        // 书架
        TabContent() {
          Shujia()
        }
        .tabBar(this.TabBuilder('书架', 3, $r("app.media.shujia"), $r("app.media.shujia")))

        // 我的
        TabContent() {
          Wode({ refreshKey: this.refreshWode })
        }
        .tabBar(this.TabBuilder('我的', 4, $r('app.media.wode'), $r('app.media.wode')))
      }
      .onChange((index: number) => {
        this.currentIndex = index
        if (index === 4) {
          this.refreshWode++
        }
      })
      .animationDuration(300)
      .backgroundColor('#F5F7FA')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
  }

  // Tab栏构建器
  @Builder TabBuilder(title: string, targetIndex: number, normalIcon: Resource, selectedIcon: Resource) {
    Column() {
      Image(this.currentIndex === targetIndex ? selectedIcon : normalIcon)
        .width(24)
        .height(24)
        .fillColor(this.currentIndex === targetIndex ? '#3498DB' : '#95A5A6')//对应页面文字变色
        .margin({ bottom: 4 })
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })

      Text(title)
        .fontSize(12)
        .fontColor(this.currentIndex === targetIndex ? '#3498DB' : '#95A5A6')
        .fontWeight(this.currentIndex === targetIndex ? FontWeight.Medium : FontWeight.Normal)
        .animation({
          duration: 200,
          curve: Curve.EaseInOut
        })
    }
    .width('100%')
    .height(56)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FFFFFF')
    .onClick(() => {
      animateTo({ duration: 200 }, () => {
        this.currentIndex = targetIndex
      })
    })
  }
}