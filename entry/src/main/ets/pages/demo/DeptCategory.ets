import { router } from '@kit.ArkUI'
import { APIS } from '../../util/api-config'
import { ApiResult } from '../../util/http-client'

interface Category {
  categoryId: number;
  name: string;
}

@Entry
@Component
struct DeptCategory {
  @State categoryList: Category[] = []

  aboutToAppear() {
    this.loadCategory()
  }

  loadCategory() {
    APIS.queryCategory().then((data: ApiResult) => {
      this.categoryList = data.data
    }).catch((error: ApiResult) => {
      this.getUIContext().showAlertDialog({
        title: '加载科室分类数据失败',
        message: error.message,
        autoCancel: true
      })
    })
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Button('返回').width(60).height(40)
          .onClick(() => router.back())
        Text('选择科室').fontSize(26).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(40)
      }
      .width('100%').padding({ left: 16, right: 16, top: 12, bottom: 12 })

      Grid() {
        ForEach(this.categoryList, (item: Category, index: number) => {
          GridItem() {
            Button(item.name)
              .width('95%').height(50)
              .fontSize(22)
              .backgroundColor('#e8f0fe')
              .fontColor('#1a73e8')
              .borderRadius(8)
              .onClick(() => {
                router.pushUrl({
                  url: 'pages/demo/DoctorPage',
                  params: { deptId: item.categoryId, deptName: item.name }
                }).catch(() => {})
              })
          }
        }, (item: Category) => item.categoryId.toString())
      }
      .columnsTemplate('1fr')
      .rowsGap(10)
      .padding(12)
      .layoutWeight(1)
    }.width('100%').height('100%')
  }
}
