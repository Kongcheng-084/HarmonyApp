import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface Patient {
  patientId: number;
  name: string;
  gender: string;
  idCard: string;
  phone: string;
  relationship: string;
}

@Entry
@Component
struct ConfirmPage {
  @State patients: Patient[] = []
  @State selectedPatientIdx: number = -1
  @State loading: boolean = true
  @State submitting: boolean = false
  @State errorMsg: string = ''

  // 从 DoctorPage 传入的参数
  @State scheduleId: number = 0
  @State doctorName: string = ''
  @State titleLevel: number = 0
  @State deptName: string = ''
  @State date: string = ''
  @State time: string = ''
  @State ampm: string = ''

  aboutToAppear() {
    const params = router.getParams() as Record<string, Object>
    this.scheduleId = params['scheduleId'] as number ?? 0
    this.doctorName = params['doctorName'] as string ?? ''
    this.titleLevel = params['titleLevel'] as number ?? 0
    this.deptName = params['deptName'] as string ?? ''
    this.date = params['date'] as string ?? ''
    this.time = params['time'] as string ?? ''
    this.ampm = params['ampm'] as string ?? ''
    this.loadPatients()
  }

  loadPatients() {
    APIS.getPatientList().then((data: ApiResult) => {
      this.patients = data.data
      if (this.patients.length > 0) {
        this.selectedPatientIdx = 0
      }
      this.loading = false
    }).catch((error: ApiResult) => {
      this.errorMsg = error.message ?? '加载失败'
      this.loading = false
    })
  }

  submit() {
    if (this.selectedPatientIdx < 0) {
      this.errorMsg = '请选择就诊人'
      return
    }
    this.submitting = true
    this.errorMsg = ''
    const patient = this.patients[this.selectedPatientIdx]
    APIS.submitAppointment({
      scheduleId: this.scheduleId,
      patientId: patient.patientId
    }).then((data: ApiResult) => {
      this.submitting = false
      router.pushUrl({
        url: 'pages/demo/SuccessPage',
        params: {
          appointmentNo: data.data?.appointmentNo ?? '',
          doctorName: this.doctorName,
          deptName: this.deptName,
          date: this.date,
          time: this.time,
          ampm: this.ampm,
          patientName: patient.name
        }
      }).catch(() => {})
    }).catch((error: ApiResult) => {
      this.submitting = false
      this.errorMsg = error.message ?? '预约失败'
    })
  }

  getTitleLabel(level: number): string {
    const TITLE_MAP: Record<number, string> = {
      1: '医师', 2: '主治医师', 3: '副主任医师', 4: '主任医师'
    }
    return TITLE_MAP[level] ?? ''
  }

  getAppointmentType(level: number): string {
    return level >= 3 ? '专家号' : '普通号'
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .onClick(() => router.back())
        Text('确认预约').fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(40)
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.loading) {
        Text('加载中...').fontSize(14).fontColor('#999').margin({ top: 40 })
      } else {
        Scroll() {
          Column({ space: 20 }) {
            // 就诊人选择
            Column({ space: 12 }) {
              Text('选择就诊人').fontSize(16).fontWeight(FontWeight.Bold)
                .alignSelf(ItemAlign.Start)

              if (this.patients.length === 0) {
                Text('暂无就诊人').fontSize(14).fontColor('#999')
                  .alignSelf(ItemAlign.Center)
              } else {
                List({ space: 10 }) {
                  ForEach(this.patients, (p: Patient, index: number) => {
                    ListItem() {
                      Row() {
                        Column() {
                          Text(p.name).fontSize(15).fontWeight(FontWeight.Bold)

                            .margin({ top: 4 })
                        }
                        .alignItems(HorizontalAlign.Start)

                        Blank()

                        Text(this.selectedPatientIdx === index ? '●' : '○')
                          .fontSize(20)
                          .fontColor(this.selectedPatientIdx === index ? '#1a73e8' : '#ccc')
                      }
                      .width('100%')
                      .height(64)
                      .padding({ left: 16, right: 16 })
                      .backgroundColor(this.selectedPatientIdx === index ? '#e8f0fe' : Color.White)
                      .borderRadius(8)
                      .onClick(() => { this.selectedPatientIdx = index })
                    }
                  }, (p: Patient) => p.patientId.toString())
                }
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16 })

            Divider().color('#e0e0e0')

            // 预约详情
            Column({ space: 12 }) {
              Text('预约详情').fontSize(16).fontWeight(FontWeight.Bold)
                .alignSelf(ItemAlign.Start)

              this.DetailRow('科室', this.deptName)
              this.DetailRow('医生', `${this.doctorName} ${this.getTitleLabel(this.titleLevel)}`)
              this.DetailRow('号别', this.getAppointmentType(this.titleLevel))
              this.DetailRow('日期', this.date)
              this.DetailRow('时段', `${this.ampm} ${this.time}`)
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
          }
          .padding({ top: 10, bottom: 100 })
        }
        .layoutWeight(1)

        // 底部提交按钮
        if (this.errorMsg) {
          Text(this.errorMsg).fontSize(13).fontColor('#ff0000').margin({ bottom: 8 })
        }
        Button(this.submitting ? '提交中...' : '确认预约')
          .width('90%').height(48)
          .fontSize(22)
          .backgroundColor(this.submitting ? '#ccc' : '#1a73e8')
          .borderRadius(8)
          .margin({ bottom: 20 })
          .onClick(() => {
            if (!this.submitting) {
              this.submit()
            }
          })
      }
    }
    .width('100%').height('100%')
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
