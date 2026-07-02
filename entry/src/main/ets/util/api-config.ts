import http from '@ohos.net.http'
import { httpRequest, httpPost, ClientParam, ApiResult } from './http-client'

// 请求基础路径（改为你的后端实际地址）
const BASE_PATH: string = 'http://10.210.129.233:9002'

/**
 * APIS类封装调用后台接口函数
 */
export class APIS {

  /**
   * 查询科室分类列表
   * @returns
   */
  static queryCategory(): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/dept/category`, http.RequestMethod.GET);
  }

  /**
   * 用户注册
   * @param params { phone, password }
   */
  static register(params: { phone: string, password: string }): Promise<ApiResult> {
    return httpPost(`${BASE_PATH}/api/user/register`, params as ClientParam, true);
  }

  /**
   * 用户登录
   * @param params { phone, password }
   */
  static login(params: { phone: string, password: string }): Promise<ApiResult> {
    return httpPost(`${BASE_PATH}/api/user/login`, params as ClientParam, true);
  }

  /**
   * 获取当前用户信息
   * @returns { name, gender, idCard, phone, address }
   */
  static getUserInfo(): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/user/info`, http.RequestMethod.GET);
  }

  /**
   * 修改用户信息
   * @param params { name, gender, idCard, phone, address }
   */
  static updateUserInfo(params: {
    name: string,
    gender: string,
    idCard: string,
    phone: string,
    address: string
  }): Promise<ApiResult> {
    let genderVal: number;
    if (params.gender === '男' || params.gender === '1') { genderVal = 1; }
    else if (params.gender === '女' || params.gender === '2') { genderVal = 2; }
    else { genderVal = parseInt(params.gender) || 0; }

    const body = {
      name: params.name,
      gender: genderVal,
      idCard: params.idCard,
      phone: params.phone,
      address: params.address
    };
    return httpPost(`${BASE_PATH}/api/user/update`, body as unknown as ClientParam, true);
  }

  /**
   * 查重身份证号 { idCard }
   * 返回 { exists: boolean }，exists=true 表示已被其他账号使用
   */
  static checkIdCard(idCard: string): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/user/checkIdCard?idCard=${idCard}`, http.RequestMethod.GET);
  }

  /**
   * @param deptId 科室ID
   */
  static getDoctors(deptId: number): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/dept/doctors?deptId=${deptId}`, http.RequestMethod.GET);
  }

  /**
   * 查询医生未来7天排班
   * @param doctorId 医生ID
   */
  static getSchedule(doctorId: number): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/schedule?doctorId=${doctorId}`, http.RequestMethod.GET);
  }

  /**
   * 获取就诊人列表
   */
  static getPatientList(): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/patient/list`, http.RequestMethod.GET);
  }

  /**
   * 添加就诊人 { name, gender, idCard, phone, relationship }
   */
  static addPatient(params: {
    name: string,
    gender: string,
    idCard: string,
    phone: string,
    relationship: number
  }): Promise<ApiResult> {
    let genderVal = parseInt(params.gender) || 0;
    if (params.gender === '男') { genderVal = 1; }
    else if (params.gender === '女') { genderVal = 2; }

    const body = {
      name: params.name,
      gender: genderVal,
      idCard: params.idCard,
      phone: params.phone,
      relationship: params.relationship
    };
    return httpPost(`${BASE_PATH}/api/patient/add`, body as unknown as ClientParam, true);
  }

  /**
   * 删除就诊人
   */
  static deletePatient(patientId: number): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/patient/${patientId}`, http.RequestMethod.DELETE);
  }

  /**
   * 提交预约 { scheduleId, patientId }
   */
  static submitAppointment(params: { scheduleId: number, patientId: number }): Promise<ApiResult> {
    return httpPost(`${BASE_PATH}/api/appointment`, {
      scheduleId: params.scheduleId.toString(),
      patientId: params.patientId.toString()
    } as ClientParam, true);
  }

  /**
   * 获取预约记录列表（当前用户全部记录）
   */
  static getAppointmentList(): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/appointment/list`, http.RequestMethod.GET);
  }

  /**
   * 获取就诊记录列表（status >= 3 已完成/已报到）
   */
  static getAppointmentHistory(): Promise<ApiResult> {
    return httpRequest(`${BASE_PATH}/api/appointment/history`, http.RequestMethod.GET);
  }
}
