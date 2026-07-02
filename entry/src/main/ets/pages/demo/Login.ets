import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

@Entry
@Component
struct Login {
  @State phone: string = ''
  @State password: string = ''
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
    return ''
  }

  onSubmit() {
    const err = this.validate()
    if (err) { this.errorMsg = err; return }
    APIS.login({ phone: this.phone, password: this.password })
      .then((data: ApiResult) => {
        router.pushUrl({ url: 'pages/demo/MainPage' }).catch(() => {})
      })
      .catch((error: ApiResult) => {
        this.errorMsg = error.message ?? '登录失败，请重试'
      })
  }

  build() {
    Stack() {
      Image($r('app.media.login'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      Column({ space: 14 }) {
        Text('云医院挂号系统').fontSize(33).margin({ top: 60, bottom: 10 })
        Text('用户登录')
          .fontSize(26).fontWeight(FontWeight.Bold).margin({ top: 60, bottom: 10 })

        TextInput({ placeholder: '请输入手机号' })
          .type(InputType.PhoneNumber).maxLength(11)
          .onChange((v: string) => {
            this.phone = v;
            this.errorMsg = ''
          })
        Text(`已输入 ${this.phone.length}/11 位`).fontSize(12).fontColor('#999').alignSelf(ItemAlign.End)

        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .onChange((v: string) => {
            this.password = v;
            this.errorMsg = '';
            this.updatePwStrength()
          })

        Row({ space: 6 }) {
          Text('强度:').fontSize(12).fontColor('#999')
          Text(this.pwStrength).fontSize(12).fontColor(this.strengthColor)
        }

        if (this.errorMsg) {
          Text(this.errorMsg).fontSize(13).fontColor('#ff0000')
        }

        Button('登录')
          .width('80%').margin({ top: 10 })
          .fontSize(22)
          .backgroundColor('#3b82f6')
          .onClick(() => this.onSubmit())

        Text('没有账号？去注册')
          .fontSize(13).fontColor('#3b82f6')
          .margin({ top: 8 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/demo/Register' }).catch(() => {
            })
          })
      }
      .width('100%').height('100%').padding(20)
    }
  }
}
