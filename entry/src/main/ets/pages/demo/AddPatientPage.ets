import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface Patient {
  patientId: number;
  name: string;
  gender: string;
  idCard: string;
  phone: string;
  relationship: number;
}

const GENDER_TEXT: Record<string, string> = { '1': '男', '2': '女' }
const RELATIONSHIP_TEXT: Record<number, string> = { 1: '自己', 2: '配偶', 3: '父母', 4: '子女', 5: '其他' }

@Entry
@Component
struct AddPatientPage {
  @State name: string = ''
  @State gender: string = '1'
  @State idCard: string = ''
  @State phone: string = ''
  @State relationship: number = 1
  @State submitting: boolean = false
  @State errorMsg: string = ''

  // 就诊人列表
  @State patientList: Patient[] = []
  @State listLoading: boolean = true

  aboutToAppear() {
    // 加载就诊人列表
    APIS.getPatientList().then((data: ApiResult) => {
      this.patientList = data.data
      this.listLoading = false
    }).catch(() => {
      this.listLoading = false
    })

    // 自动填充当前用户信息
    APIS.getUserInfo().then((data: ApiResult) => {
      if (data && data.data) {
        const info = data.data as Record<string, Object>
        if (info.name) { this.name = info.name as string }
        if (info.gender !== undefined && info.gender !== null) {
          if (info.gender === 1 || info.gender === '1' || info.gender === '男') {
            this.gender = '1'
          } else if (info.gender === 2 || info.gender === '2' || info.gender === '女') {
            this.gender = '2'
          }
        }
        if (info.idCard) { this.idCard = info.idCard as string }
        if (info.phone) { this.phone = info.phone as string }
      }
    }).catch(() => {})
  }

  checkDuplicate(): string | null {
    if (!this.idCard && !this.phone) { return null }
    for (let i = 0; i < this.patientList.length; i++) {
      const p = this.patientList[i]
      if (this.idCard && p.idCard === this.idCard) {
        return `身份证 ${this.idCard} 已被就诊人「${p.name}」使用`
      }
      if (this.phone && p.phone === this.phone) {
        return `手机号 ${this.phone} 已被就诊人「${p.name}」使用`
      }
    }
    return null
  }

  submit() {
    if (!this.name) { this.errorMsg = '姓名不能为空'; return }
    if (!this.idCard) { this.errorMsg = '身份证号不能为空'; return }
    if (!this.phone) { this.errorMsg = '手机号不能为空'; return }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) { this.errorMsg = '手机号格式不正确'; return }

    const dupMsg = this.checkDuplicate()
    if (dupMsg) { this.errorMsg = dupMsg; return }

    this.submitting = true
    this.errorMsg = ''
    APIS.checkIdCard(this.idCard).then((data: ApiResult) => {
      if (data.data?.exists) {
        this.submitting = false
        this.errorMsg = '该身份证号已被其他账号使用'
        return
      }
      this.doSubmit()
    }).catch((error: ApiResult) => {
      this.submitting = false
      this.errorMsg = error.message ?? '查重失败'
    })
  }

  doSubmit() {
    APIS.addPatient({
      name: this.name,
      gender: this.gender,
      idCard: this.idCard,
      phone: this.phone,
      relationship: this.relationship
    }).then(() => {
      this.submitting = false
      router.back()
    }).catch((error: ApiResult) => {
      this.submitting = false
      this.errorMsg = error.message ?? '添加失败'
    })
  }

  deletePatient(patientId: number) {
    APIS.deletePatient(patientId).then(() => {
      const idx = this.patientList.findIndex((p: Patient) => p.patientId === patientId)
      if (idx >= 0) {
        this.patientList.splice(idx, 1)
      }
    }).catch((error: ApiResult) => {
      this.errorMsg = error.message ?? '删除失败'
    })
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .onClick(() => router.back())
        Text('添加就诊人').fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(40)
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      // 表单 + 列表
      Scroll() {
        Column({ space: 0 }) {
          // 表单区域
          this.FormRow('姓名', '请输入姓名', this.name, (v: string) => { this.name = v })
          Divider()

          Row() {
            Text('性别').fontSize(14).fontColor('#999').width(80)
            Row({ space: 16 }) {
              Button('男')
                .fontSize(13).width(60).height(32)
                .backgroundColor(this.gender === '1' ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.gender === '1' ? '#fff' : '#666')
                .borderRadius(6)
                .onClick(() => { this.gender = '1' })
              Button('女')
                .fontSize(13).width(60).height(32)
                .backgroundColor(this.gender === '2' ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.gender === '2' ? '#fff' : '#666')
                .borderRadius(6)
                .onClick(() => { this.gender = '2' })
            }
            Blank()
          }
          .width('100%').height(50).padding({ right: 16 })
          Divider()

          this.FormRow('身份证号', '请输入身份证号', this.idCard, (v: string) => { this.idCard = v })
          Divider()
          this.FormRow('手机号', '请输入手机号', this.phone, (v: string) => { this.phone = v })
          Divider()

          Column({ space: 10 }) {
            Text('关系').fontSize(14).fontColor('#999').alignSelf(ItemAlign.Start)
            Row({ space: 10 }) {
              Button('自己').layoutWeight(1).height(32).fontSize(12)
                .backgroundColor(this.relationship === 1 ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.relationship === 1 ? '#fff' : '#666')
                .borderRadius(6).onClick(() => { this.relationship = 1 })
              Button('配偶').layoutWeight(1).height(32).fontSize(12)
                .backgroundColor(this.relationship === 2 ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.relationship === 2 ? '#fff' : '#666')
                .borderRadius(6).onClick(() => { this.relationship = 2 })
              Button('父母').layoutWeight(1).height(32).fontSize(12)
                .backgroundColor(this.relationship === 3 ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.relationship === 3 ? '#fff' : '#666')
                .borderRadius(6).onClick(() => { this.relationship = 3 })
            }
            Row({ space: 10 }) {
              Button('子女').layoutWeight(1).height(32).fontSize(12)
                .backgroundColor(this.relationship === 4 ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.relationship === 4 ? '#fff' : '#666')
                .borderRadius(6).onClick(() => { this.relationship = 4 })
              Button('其他').layoutWeight(1).height(32).fontSize(12)
                .backgroundColor(this.relationship === 5 ? '#3b82f6' : '#f0f0f0')
                .fontColor(this.relationship === 5 ? '#fff' : '#666')
                .borderRadius(6).onClick(() => { this.relationship = 5 })
              Blank().layoutWeight(1)
            }
          }
          .width('100%').margin({ top: 4, bottom: 4 })

          Divider().color('#e0e0e0').margin({ top: 8 })

          // 已有就诊人列表
          Column() {
            Text('已有就诊人')
              .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#666')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 12 })

            if (this.listLoading) {
              Text('加载中...').fontSize(13).fontColor('#999').margin({ top: 8 })
            } else if (this.patientList.length === 0) {
              Text('暂无就诊人').fontSize(13).fontColor('#999').margin({ top: 8 })
            } else {
              Column({ space: 8 }) {
                ForEach(this.patientList, (p: Patient) => {
                  Row() {
                    Column() {
                      Text(p.name).fontSize(14).fontWeight(FontWeight.Bold)
                      Text(`${GENDER_TEXT[p.gender] ?? '未知'} · ${RELATIONSHIP_TEXT[p.relationship] ?? '未知'} · ${p.phone}`).fontSize(12).fontColor('#999')
                        .margin({ top: 2 })
                    }
                    .alignItems(HorizontalAlign.Start)

                    Blank()

                    Button('X')
                      .fontSize(11).height(28).width(48)
                      .backgroundColor('#fee2e2')
                      .fontColor('#ef4444')
                      .borderRadius(4)
                      .onClick(() => { this.deletePatient(p.patientId) })
                  }
                  .width('100%')
                  .height(48)
                  .padding({ left: 12, right: 12 })
                  .backgroundColor('#fafafa')
                  .borderRadius(6)
                }, (p: Patient) => p.patientId.toString())
              }
              .margin({ top: 10 })
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 80 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 20 })
      }
      .layoutWeight(1)

      // 底部按钮
      if (this.errorMsg) {
        Text(this.errorMsg).fontSize(13).fontColor('#ff0000').margin({ bottom: 8 })
      }
      Text("不填信息默认添加自己为就诊人").fontSize(13).fontColor('#ff484848').margin({ bottom: 8 })
      Button(this.submitting ? '提交中...' : '确认添加')
        .width('90%').height(48)
        .fontSize(22)
        .backgroundColor(this.submitting ? '#ccc' : '#3b82f6')
        .borderRadius(8)
        .margin({ bottom: 20 })
        .onClick(() => {
          if (!this.submitting) { this.submit() }
        })
    }
    .width('100%').height('100%')
  }

  @Builder
  FormRow(label: string, placeholder: string, value: string, onChange: (v: string) => void) {
    Row() {
      Text(label).fontSize(14).fontColor('#999').width(80)
      TextInput({ placeholder: placeholder, text: value })
        .fontSize(14).fontColor('#333').layoutWeight(1)
        .textAlign(TextAlign.End)
        .backgroundColor(Color.Transparent)
        .onChange(onChange)
    }
    .width('100%')
    .height(50)
    .alignItems(VerticalAlign.Center)
  }
}
