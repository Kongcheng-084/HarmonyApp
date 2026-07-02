import { router } from '@kit.ArkUI'

@Entry
@Component
struct SuccessPage {
  @State appointmentNo: string = ''
  @State doctorName: string = ''
  @State deptName: string = ''
  @State date: string = ''
  @State time: string = ''
  @State ampm: string = ''
  @State patientName: string = ''

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    this.appointmentNo = params['appointmentNo'] as string ?? ''
    this.doctorName = params['doctorName'] as string ?? ''
    this.deptName = params['deptName'] as string ?? ''
    this.date = params['date'] as string ?? ''
    this.time = params['time'] as string ?? ''
    this.ampm = params['ampm'] as string ?? ''
    this.patientName = params['patientName'] as string ?? ''
  }

  build() {
    Column() {
      // 成功图标
      Text('✓')
        .fontSize(64)
        .fontColor('#00aa00')
        .margin({ top: 80, bottom: 20 })

      Text('预约成功')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 8 })

      Text(`预约号：${this.appointmentNo}`)
        .fontSize(16)
        .fontColor('#1a73e8')
        .fontWeight(FontWeight.Bold)
        .margin({ bottom: 40 })

      // 预约详情卡片
      Column({ space: 16 }) {
        this.DetailRow('就诊人', this.patientName)
        Divider().color('#f0f0f0')
        this.DetailRow('科室', this.deptName)
        Divider().color('#f0f0f0')
        this.DetailRow('医生', this.doctorName)
        Divider().color('#f0f0f0')
        this.DetailRow('日期', this.date)
        Divider().color('#f0f0f0')
        this.DetailRow('时段', `${this.ampm} ${this.time}`)
      }
      .width('85%')
      .padding({ left: 24, right: 24, top: 20, bottom: 20 })
      .backgroundColor(Color.White)
      .borderRadius(12)
      .shadow({ radius: 8, color: '#20000000', offsetY: 2 })

      Blank().layoutWeight(1)

      // 返回主页按钮
      Button('返回主页')
        .width('70%').height(48)
        .fontSize(22)
        .backgroundColor('#1a73e8')
        .borderRadius(8)
        .margin({ bottom: 60 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/demo/MainPage' })
        })
    }
    .width('100%').height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  DetailRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(14).fontColor('#999').width(60)
      Text(value).fontSize(14).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
    }
    .width('100%')
    .height(36)
  }
}
