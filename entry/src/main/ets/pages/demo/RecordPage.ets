import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface AppointmentRecord {
  appointmentId: number;
  appointmentNo: string;
  deptName: string;
  doctorName: string;
  titleLevel: number;
  visitTime: string;
  status: number;
  appointmentType: number;
}

const TITLE_MAP: Record<number, string> = {
  1: '医师', 2: '主治医师', 3: '副主任医师', 4: '主任医师'
}

const STATUS_TEXT: Record<number, string> = {
  1: '预约中', 2: '已取消', 3: '已报到', 4: '已完成'
}

const STATUS_COLOR: Record<number, string> = {
  1: '#1a73e8', 2: '#999', 3: '#00aa00', 4: '#666'
}

const STATUS_BG_COLOR: Record<number, string> = {
  1: '#e8f0fe', 2: '#f5f5f5', 3: '#e6f9e6', 4: '#f0f0f0'
}

@Entry
@Component
struct RecordPage {
  @State allRecords: AppointmentRecord[] = []
  @State historyRecords: AppointmentRecord[] = []
  @State loading: boolean = true
  @State errorMsg: string = ''
  @State currentTab: number = 0

  aboutToAppear() {
    this.loadAllRecords()
    this.loadHistory()
  }

  loadAllRecords() {
    APIS.getAppointmentList().then((data: ApiResult) => {
      this.allRecords = data.data
      this.loading = false
    }).catch((error: ApiResult) => {
      this.errorMsg = error.message ?? '加载失败'
      this.loading = false
    })
  }

  loadHistory() {
    APIS.getAppointmentHistory().then((data: ApiResult) => {
      this.historyRecords = data.data
    }).catch(() => {})
  }

  getStatusText(status: number): string {
    return STATUS_TEXT[status] ?? '未知'
  }

  getStatusColor(status: number): string {
    return STATUS_COLOR[status] ?? '#999'
  }

  getStatusBgColor(status: number): string {
    return STATUS_BG_COLOR[status] ?? '#f5f5f5'
  }

  getTypeText(type: number): string {
    return type === 2 ? '专家号' : '普通号'
  }

  getTitleLabel(level: number): string {
    return TITLE_MAP[level] ?? ''
  }

  formatDate(dateStr: string): string {
    if (!dateStr) return ''
    // "2026-05-18T08:00:00" -> "2026-05-18 08:00"
    return dateStr.replace('T', ' ').substring(0, 16)
  }

  getEmptyText(): string {
    return this.currentTab === 0 ? '暂无预约记录' : '暂无就诊记录'
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .onClick(() => router.back())
        Text('我的记录').fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(40)
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      // Tabs
      if (this.loading) {
        Text('加载中...').fontSize(14).fontColor('#999').margin({ top: 40 })
      } else if (this.errorMsg) {
        Text(this.errorMsg).fontSize(14).fontColor('#ff0000').margin({ top: 40 })
      } else {
        Tabs({ barPosition: BarPosition.Start, index: this.currentTab }) {
          TabContent() {
            this.RecordList(this.allRecords)
          }
          .tabBar(this.TabItem('预约记录'))

          TabContent() {
            this.RecordList(this.historyRecords)
          }
          .tabBar(this.TabItem('就诊记录'))
        }
        .barMode(BarMode.Fixed)
        .onChange((index: number) => {
          this.currentTab = index
        })
      }
    }
    .width('100%').height('90%')
    .backgroundColor('#ffe7e5e5')
  }

  @Builder
  TabItem(text: string) {
    Row() {
      Text(text)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
    }
    .width('50%')
    .height(44)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  RecordList(records: AppointmentRecord[]) {
    if (records.length === 0) {
      Text(this.getEmptyText()).fontSize(14).fontColor('#999').margin({ top: 40 })
    } else {
      Scroll() {
        Column({ space: 12 }) {
          ForEach(records, (item: AppointmentRecord) => {
            Column({ space: 10 }) {
              // 顶部行：预约号 + 状态
              Row() {
                Text(item.appointmentNo)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333')

                Blank()

                Text(this.getStatusText(item.status))
                  .fontSize(12)
                  .fontColor(this.getStatusColor(item.status))
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .backgroundColor(this.getStatusBgColor(item.status))
                  .borderRadius(12)
              }
              .width('100%')

              // 详情信息
              Column({ space: 6 }) {
                Row() {
                  Text('科室').fontSize(13).fontColor('#999').width(50)
                  Text(item.deptName).fontSize(13).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
                }
                .width('100%')

                Row() {
                  Text('医生').fontSize(13).fontColor('#999').width(50)
                  Text(`${item.doctorName} ${this.getTitleLabel(item.titleLevel)}`)
                    .fontSize(13).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
                }
                .width('100%')

                Row() {
                  Text('号别').fontSize(13).fontColor('#999').width(50)
                  Text(this.getTypeText(item.appointmentType))
                    .fontSize(13).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
                }
                .width('100%')

                Row() {
                  Text('时间').fontSize(13).fontColor('#999').width(50)
                  Text(this.formatDate(item.visitTime))
                    .fontSize(13).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(10)
            .shadow({ radius: 4, color: '#10000000', offsetY: 2 })
          }, (item: AppointmentRecord) => item.appointmentId.toString())
        }
        .padding(12)
      }
      .layoutWeight(1)
    }
  }
}
