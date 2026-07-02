import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

@Entry
@Component
struct Register {
  @State phone: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State errorMsg: string = ''

  @State pwStrength: string = ''
  @State strengthColor: ResourceColor = '#999'

  updatePwStrength() {
    if (this.password.length < 1) { this.pwStrength = ''; this.strengthColor = '#999'; return }
    if (this.password.length >= 6 && /[A-Za-z]/.test(this.password) && /\d/.test(this.password)) {
      this.pwStrength = '强'; this.strengthColor = '#00aa00'; return
    }
    if (this.password.length >= 6) { this.pwStrength = '中'; this.strengthColor = '#ff8800'; return }
    this.pwStrength = '弱'; this.strengthColor = '#ff0000'
  }

  validate(): string {
    if (!/^\d{11}$/.test(this.phone)) return '手机号必须为11位数字'
    if (this.password.length < 6) return '密码至少6位'
    if (!/[A-Za-z]/.test(this.password)) return '密码需包含字母'
    if (!/\d/.test(this.password)) return '密码需包含数字'
    if (this.password !== this.confirmPassword) return '两次密码不一致'
    return ''
  }

  onSubmit() {
    const err = this.validate()
    if (err) { this.errorMsg = err; return }
    APIS.register({ phone: this.phone, password: this.password })
      .then((data: ApiResult) => {
        router.replaceUrl({ url: 'pages/demo/Login' }).catch(() => {})
      })
      .catch((error: ApiResult) => {
        this.errorMsg = error.message ?? '注册失败，请重试'
      })
  }

  build() {
    Column({ space: 14 }) {
      Text('注册账号')
        .fontSize(26).fontWeight(FontWeight.Bold).margin({ top: 60, bottom: 10 })

      TextInput({ placeholder: '请输入手机号' })
        .type(InputType.PhoneNumber).maxLength(11)
        .onChange((v: string) => { this.phone = v; this.errorMsg = '' })
      Text(`已输入 ${this.phone.length}/11 位`).fontSize(12).fontColor('#999').alignSelf(ItemAlign.End)

      TextInput({ placeholder: '请输入密码' })
        .type(InputType.Password)
        .onChange((v: string) => { this.password = v; this.errorMsg = ''; this.updatePwStrength() })
      Text("密码需要六位，包含大小写字母，数字").fontSize(12).fontColor('#999');
      Row({ space: 6 }) {
        Text('强度:').fontSize(12).fontColor('#999')
        Text(this.pwStrength).fontSize(12).fontColor(this.strengthColor)
      }

      TextInput({ placeholder: '请再次输入密码' })
        .type(InputType.Password)
        .onChange((v: string) => { this.confirmPassword = v; this.errorMsg = '' })

      if (this.errorMsg) {
        Text(this.errorMsg).fontSize(13).fontColor('#ff0000')
      }

      Button('注册并登录')
        .width('80%').margin({ top: 10 })
        .fontSize(22)
        .backgroundColor('#3b82f6')
        .onClick(() => this.onSubmit())

      Text('已有账号？去登录')
        .fontSize(13).fontColor('#3b82f6')
        .margin({ top: 8 })
        .onClick(() => {
          router.back()
        })
    }
    .width('100%').height('100%').padding(20)
  }
}
