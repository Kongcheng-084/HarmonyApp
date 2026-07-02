import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface DoctorItem {
  doctorId: number;
  name: string;
  titleLevel: number;
  deptName: string;
}

interface ScheduleSlot {
  scheduleId: number;
  time: string;
  ampm: string;
  remain: number;
}

interface DaySchedule {
  date: string;
  slots: ScheduleSlot[];
}

const TITLE_MAP: Record<number, string> = {
  1: '医师',
  2: '主治医师',
  3: '副主任医师',
  4: '主任医师',
}

@Entry
@Component
struct DoctorPage {
  @State doctors: DoctorItem[] = []
  @State selectedIdx: number = 0
  @State scheduleData: DaySchedule[] = []
  @State selectedDateIdx: number = 0
  @State selectedSlot: ScheduleSlot | null = null
  @State loading: boolean = true
  @State deptName: string = ''

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    this.deptName = params['deptName'] as string ?? ''
    this.loadDoctors(params['deptId'] as number ?? 0)
  }

  loadDoctors(deptId: number) {
    APIS.getDoctors(deptId).then((data: ApiResult) => {
      this.doctors = data.data
      if (this.doctors.length > 0) {
        this.selectedIdx = 0
        this.loadSchedule(this.doctors[0].doctorId)
      }
      this.loading = false
    }).catch((error: ApiResult) => {
      this.loading = false
    })
  }

  loadSchedule(doctorId: number) {
    this.selectedDateIdx = 0
    this.selectedSlot = null
    APIS.getSchedule(doctorId).then((data: ApiResult) => {
      this.scheduleData = data.data
    }).catch(() => {
      this.scheduleData = []
    })
  }

  onSelectDoctor(index: number) {
    this.selectedIdx = index
    this.loadSchedule(this.doctors[index].doctorId)
  }

  getCurrentSlots(): ScheduleSlot[] {
    if (this.selectedDateIdx >= 0 && this.selectedDateIdx < this.scheduleData.length) {
      return this.scheduleData[this.selectedDateIdx].slots
    }
    return []
  }

  formatDate(dateStr: string): string {
    // "2026-05-29" -> "05/29"
    const parts = dateStr.split('-')
    if (parts.length >= 3) {
      return `${parts[1]}/${parts[2]}`
    }
    return dateStr
  }

  formatFullDate(dateStr: string): string {
    const parts = dateStr.split('-')
    if (parts.length >= 3) {
      return `${parts[0]}年${parts[1]}月${parts[2]}日`
    }
    return dateStr
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .onClick(() => router.back())
        Text(this.deptName).fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(40)
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.loading) {
        Text('加载中...').fontSize(14).fontColor('#999').margin({ top: 40 })
      } else if (this.doctors.length === 0) {
        Text('暂无医生排班').fontSize(14).fontColor('#999').margin({ top: 40 })
      } else {
        // 主内容区：左右分栏
        Row({ space: 0 }) {
          // 左侧：医生列表
          Column() {
            List() {
              ForEach(this.doctors, (item: DoctorItem, index: number) => {
                ListItem() {
                  Column() {
                    Text(item.name)
                      .fontSize(14)
                      .fontWeight(this.selectedIdx === index ? FontWeight.Bold : FontWeight.Normal)
                      .fontColor(this.selectedIdx === index ? '#1a73e8' : '#333')
                    Text(TITLE_MAP[item.titleLevel] ?? '')
                      .fontSize(11)
                      .fontColor('#999')
                      .margin({ top: 4 })
                  }
                  .width('100%')
                  .height(60)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(this.selectedIdx === index ? '#e8f0fe' : Color.White)
                  .onClick(() => this.onSelectDoctor(index))
                }
              }, (item: DoctorItem) => item.doctorId.toString())
            }
            .width(100)
            .height('100%')
            .backgroundColor('#f8f8f8')
          }
          .width(100)

          Divider().vertical(true).color('#e0e0e0')

          // 右侧：排班信息
          Column() {
            // 日期标签栏
            if (this.scheduleData.length > 0) {
              Scroll() {
                Row({ space: 16 }) {
                  ForEach(this.scheduleData, (item: DaySchedule, index: number) => {
                    Column() {
                      Text(this.formatDate(item.date))
                        .fontSize(13)
                        .fontColor(this.selectedDateIdx === index ? '#1a73e8' : '#666')
                        .fontWeight(this.selectedDateIdx === index ? FontWeight.Bold : FontWeight.Normal)
                      Text(this.selectedDateIdx === index ? '▼' : '')
                        .fontSize(10).fontColor('#1a73e8').height(16)
                    }
                    .onClick(() => {
                      this.selectedDateIdx = index
                      this.selectedSlot = null
                    })
                    .padding({ top: 8, bottom: 8 })
                  }, (item: DaySchedule, index: number) => item.date + index.toString())
                }
                .padding({ left: 12, right: 12 })
              }
              .width('100%')
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)

              Divider().color('#e0e0e0')

              // 时间段列表
              Column({ space: 0 }) {
                Text(this.formatFullDate(this.scheduleData[this.selectedDateIdx]?.date ?? ''))
                  .fontSize(16).fontWeight(FontWeight.Bold)
                  .margin({ top: 16, bottom: 12 })
                  .alignSelf(ItemAlign.Start)
                  .margin({ left: 16 })

                if (this.getCurrentSlots().length === 0) {
                  Text('当天无排班').fontSize(14).fontColor('#999').margin({ top: 20 })
                } else {
                  ForEach(this.getCurrentSlots(), (slot: ScheduleSlot, index: number) => {
                    Row() {
                      Column() {
                        Text(slot.ampm).fontSize(13).fontColor('#666')
                        Text(slot.time).fontSize(14).fontColor('#333').margin({ top: 4 })
                      }
                      .alignItems(HorizontalAlign.Start)

                      Blank()

                      Text(slot.remain > 0 ? `余号 ${slot.remain}` : '已满')
                        .fontSize(13)
                        .fontColor(slot.remain > 0 ? '#00aa00' : '#ff0000')
                    }
                    .width('100%')
                    .height(56)
                    .padding({ left: 16, right: 16 })
                    .backgroundColor(this.selectedSlot === slot ? '#e8f0fe' : Color.Transparent)
                    .onClick(() => {
                      if (slot.remain > 0) {
                        this.selectedSlot = slot
                      }
                    })
                    Divider().color('#f0f0f0')
                  }, (slot: ScheduleSlot) => slot.scheduleId.toString())
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            } else {
              Text('该医生暂无排班').fontSize(14).fontColor('#999').margin({ top: 40 })
            }
          }
          .layoutWeight(1)
        }
        .layoutWeight(1)

        // 底部确认预约按钮
        if (this.selectedSlot !== null) {
          Row() {
            Column() {
              Text(`${this.doctors[this.selectedIdx].name} · ${this.scheduleData[this.selectedDateIdx]?.date ?? ''} ${this.selectedSlot.ampm} ${this.selectedSlot.time}`)
                .fontSize(13).fontColor('#666')
              Text(this.selectedSlot.remain > 0 ? `余号 ${this.selectedSlot.remain}` : '已满')
                .fontSize(12)
                .fontColor(this.selectedSlot.remain > 0 ? '#00aa00' : '#ff0000')
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Button('确认预约')
              .fontSize(22)
              .width(120).height(44)
              .backgroundColor(this.selectedSlot.remain > 0 ? '#1a73e8' : '#ccc')
              .borderRadius(8)
              .enabled(this.selectedSlot.remain > 0)
              .onClick(() => {
                const slot = this.selectedSlot
                if (slot === null) { return }
                const doctor = this.doctors[this.selectedIdx]
                const day = this.scheduleData[this.selectedDateIdx]
                router.pushUrl({
                  url: 'pages/demo/ConfirmPage',
                  params: {
                    scheduleId: slot.scheduleId,
                    doctorName: doctor.name,
                    titleLevel: doctor.titleLevel,
                    deptName: this.deptName,
                    date: day.date,
                    time: slot.time,
                    ampm: slot.ampm
                  }
                }).catch(() => {})
              })
          }
          .width('100%')
          .height(72)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .backgroundColor(Color.White)
          .shadow({ radius: 4, color: '#10000000', offsetY: -2 })
        }
      }
    }
    .width('100%').height('100%')
  }
}
