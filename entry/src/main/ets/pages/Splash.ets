import router from '@ohos.router'

@Entry
@Component
struct Splash {
  @State contentOpacity: number = 0
  @State contentScale: number = 0.8
  @State countDown: number = 3

  aboutToAppear() {
    this.startCountDown()
  }

  startCountDown() {
    let timer = setInterval(() => {
      if (this.countDown > 0) {
        this.countDown--
      } else {
        clearInterval(timer)
        this.navigateToHome()
      }
    }, 1000)
  }

  navigateToHome() {
    router.replaceUrl({
      url: 'pages/Index'
    })
  }

  build() {
    Stack() {
      Column() {
        Column() {
          Image($r('app.media.tubiao'))
            .width(120)
            .height(120)
            .borderRadius(24)
            .objectFit(ImageFit.Cover)
            .shadow({ radius: 20, color: '#3498DB40', offsetX: 0, offsetY: 8 })

          Text('书阅')
            .fontSize(36)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2C3E50')
            .margin({ top: 24 })

          Text('让阅读成为习惯')
            .fontSize(16)
            .fontColor('#7F8C8D')
            .margin({ top: 8 })
        }
        .opacity(this.contentOpacity)
        .scale({ x: this.contentScale, y: this.contentScale })
        .animation({ duration: 800, curve: Curve.EaseOut })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      Row() {
        Text(`${this.countDown}s`)
          .fontSize(14)
          .fontColor('#95A5A6')

        Text('跳过')
          .fontSize(14)
          .fontColor('#3498DB')
          .margin({ left: 8 })
          .onClick(() => {
            this.navigateToHome()
          })
      }
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      .backgroundColor('#FFFFFF')
      .borderRadius(50)
      .shadow({ radius: 8, color: '#00000010', offsetX: 0, offsetY: 2 })
      .opacity(this.contentOpacity)
      .animation({ duration: 600, curve: Curve.EaseOut, delay: 300 })
      .position({ right: 20, bottom: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FA')
    .onAppear(() => {
      animateTo({ duration: 100, curve: Curve.EaseOut }, () => {
        this.contentOpacity = 1
        this.contentScale = 1
      })
    })
  }
}
