import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface UserInfo {
  name: string;
  gender: string;
  idCard: string;
  phone: string;
  address: string;
}

@Entry
@Component
struct ProfilePage {
  @State userInfo: UserInfo = {} as UserInfo
  @State loading: boolean = true
  @State errorMsg: string = ''
  @State isEditing: boolean = false
  @State saveMsg: string = ''

  // 编辑时的临时数据
  @State editName: string = ''
  @State editGender: string = ''
  @State editIdCard: string = ''
  @State editPhone: string = ''
  @State editAddress: string = ''

  aboutToAppear() {
    this.loadUserInfo()
  }

  loadUserInfo() {
    APIS.getUserInfo().then((data: ApiResult) => {
      if (data && data.data) {
        this.userInfo = data.data
      }
      this.loading = false
    }).catch((error: ApiResult) => {
      this.errorMsg = error.message ?? '加载失败'
      this.loading = false
    })
  }

  startEdit() {
    this.isEditing = true
    this.editName = this.userInfo.name ?? ''
    this.editGender = this.userInfo.gender ?? ''
    this.editIdCard = this.userInfo.idCard ?? ''
    this.editPhone = this.userInfo.phone ?? ''
    this.editAddress = this.userInfo.address ?? ''
    this.saveMsg = ''
  }

  cancelEdit() {
    this.isEditing = false
    this.saveMsg = ''
  }

  saveEdit() {
    if (!this.editName) { this.saveMsg = '姓名不能为空'; return }
    if (!this.editPhone) { this.saveMsg = '手机号不能为空'; return }

    // 身份证号被修改时才查重
    if (this.editIdCard !== this.userInfo.idCard) {
      this.saveMsg = '查重中...'
      APIS.checkIdCard(this.editIdCard).then((data: ApiResult) => {
        if (data.data?.exists) {
          this.saveMsg = '该身份证号已被其他账号使用'
          return
        }
        this.doSave()
      }).catch((error: ApiResult) => {
        this.saveMsg = error.message ?? '查重失败'
      })
    } else {
      this.doSave()
    }
  }

  doSave() {
    this.saveMsg = '保存中...'
    APIS.updateUserInfo({
      name: this.editName,
      gender: this.editGender,
      idCard: this.editIdCard,
      phone: this.editPhone,
      address: this.editAddress,
    }).then((data: ApiResult) => {
      this.isEditing = false
      this.saveMsg = ''
      this.loadUserInfo()
    }).catch((error: ApiResult) => {
      this.saveMsg = error.message ?? '保存失败'
    })
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .backgroundColor('#ff205ad2').fontColor('#ffffffff')
          .onClick(() => router.back())
        Text('我的信息').fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        if (!this.isEditing) {
          Button('编辑').fontSize(13).width(60).height(40)
            .backgroundColor('#ff205ad2').fontColor('#ffffffff')
            .onClick(() => this.startEdit())
        }
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (this.loading) {
        Text('加载中...').fontSize(14).fontColor('#ff808080').margin({ top: 40 })
      } else if (this.errorMsg && this.userInfo.name === undefined) {
        Text(this.errorMsg).fontSize(14).fontColor('#ff0000').margin({ top: 40 })
      } else if (this.isEditing) {
        // 编辑模式
        Column({ space: 0 }) {
          this.EditRow('姓名', this.editName, (v: string) => { this.editName = v })
          Divider()
          this.EditRow('性别', this.editGender, (v: string) => { this.editGender = v })
          Divider()
          this.EditRow('身份证号', this.editIdCard, (v: string) => { this.editIdCard = v })
          Divider()
          this.EditRow('手机号', this.editPhone, (v: string) => { this.editPhone = v })
          Divider()
          this.EditRow('家庭地址', this.editAddress, (v: string) => { this.editAddress = v })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 20 })

        if (this.saveMsg) {
          Text(this.saveMsg).fontSize(13)
            .fontColor(this.saveMsg === '保存中...' ? '#999' : '#ff0000')
            .margin({ top: 20 })
        }

        Row({ space: 20 }) {
          Button('取消')
            .width('35%').height(48)
            .fontSize(22)
            .backgroundColor('#ffd9d9d9')
            .fontColor('#ff2096d4')
            .borderRadius(8)
            .onClick(() => this.cancelEdit())
          Button('保存')
            .width('35%').height(48)
            .fontSize(22)
            .backgroundColor('#3b82f6')
            .borderRadius(8)
            .onClick(() => this.saveEdit())
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 30 })

        Blank().layoutWeight(1)
      } else {
        // 查看模式
        Column({ space: 0 }) {
          this.InfoRow('姓名', this.userInfo.name)
          Divider()
          this.InfoRow('性别', this.userInfo.gender)
          Divider()
          this.InfoRow('身份证号', this.userInfo.idCard)
          Divider()
          this.InfoRow('手机号', this.userInfo.phone)
          Divider()
          this.InfoRow('家庭地址', this.userInfo.address)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 20 })

        // 就诊记录 & 添加就诊人
        Row({ space: 16 }) {
          Button('就诊记录')
            .layoutWeight(1).height(48)
            .fontSize(22)
            .backgroundColor('#3b82f6')
            .borderRadius(8)
            .onClick(() => {
              router.pushUrl({ url: 'pages/demo/RecordPage' }).catch(() => {})
            })
          Button('添加就诊人')
            .layoutWeight(1).height(48)
            .fontSize(22)
            .backgroundColor('#10b981')
            .borderRadius(8)
            .onClick(() => {
              router.pushUrl({ url: 'pages/demo/AddPatientPage' }).catch(() => {})
            })
        }
        .width('85%')
        .margin({ top: 40 })

        Blank().layoutWeight(1)
      }
    }
    .width('100%').height('100%')
  }

  @Builder
  InfoRow(label: string, value: string) {
    Row() {
      Text(label).fontSize(14).fontColor('#999').width(80)
      Text(value).fontSize(14).fontColor('#333').layoutWeight(1).textAlign(TextAlign.End)
    }
    .width('100%')
    .height(50)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  EditRow(label: string, value: string, onChange: (v: string) => void) {
    Row() {
      Text(label).fontSize(14).fontColor('#999').width(80)
      TextInput({ text: value })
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
