import { router } from '@kit.ArkUI'

@Entry
@Component
struct MainPage {

  build() {
    Column({ space: 20 }) {
      Text('首页')
        .fontSize(26).fontWeight(FontWeight.Bold).margin({ top: 60, bottom: 20 })


      Button('前往预约')
        .width('70%').height(150)
        .fontSize(22)
        .backgroundColor('#e8f0fe')
        .fontColor('#ff0f79ca')
        .borderRadius(8)
        .onClick(() => {
          router.pushUrl({ url: 'pages/demo/DeptCategory' }).catch(() => {})
        })

      Button('我的信息')
        .width('70%').height(150)
        .fontSize(22)
        .backgroundColor('#e8f0fe')
        .fontColor('#1a73e8')
        .borderRadius(8)
        .onClick(() => {
          router.pushUrl({ url: 'pages/demo/ProfilePage' }).catch(() => {})
        })


    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
  }
}
