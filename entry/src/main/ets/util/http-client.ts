import http from '@ohos.net.http';

/**
 * 客户端数据
 */
export interface ClientParam {
  [key: string]: string | string [];
}

// 通用接口返回格式
export interface ApiResult {
  code: number;
  message: string;
  data?: any;
}

// 手动维护的 session cookie，跨请求保持
let sessionCookie: string = '';

// 最近一次响应的原始 header 数据（调试用）
let lastRawHeader: string = '';

/**
 * 从响应头中提取 Set-Cookie
 */
function tryExtractCookie(data: http.HttpResponse): void {
  try {
    lastRawHeader = JSON.stringify(data.header ?? 'null');
    const headers = data.header;
    if (!headers) return;
    const rec = headers as Record<string, Object>;
    const keys = ['Set-Cookie', 'set-cookie', 'SET-COOKIE'];
    for (const key of keys) {
      const cookieVal = rec[key];
      if (cookieVal !== undefined && cookieVal !== null) {
        const str = String(cookieVal);
        const match = str.match(/JSESSIONID=[^;]+/);
        if (match) {
          sessionCookie = match[0];
          return;
        }
      }
    }
  } catch (_) {
    // 忽略提取异常
  }
}

/**
 * 构建请求头，自动附加 session cookie
 */
function buildHeaders(isJson: boolean = false): Object {
  const h: Record<string, string> = {};
  if (isJson) {
    h['Content-Type'] = 'application/json';
  } else {
    h['Content-Type'] = 'application/x-www-form-urlencoded';
  }
  if (sessionCookie) {
    h['Cookie'] = sessionCookie;
  }
  return h;
}

/**
 * 构建 GET 请求头
 */
function buildHeadersGet(): Object {
  if (sessionCookie) {
    return { 'Cookie': sessionCookie };
  }
  return {};
}

/**
 * 判断客户端参数是否为空
 * @param params
 * @returns
 */
function isEmptyParams(params: ClientParam): boolean {
  if (null === params || undefined === params) {
    return true;
  }
  for (let key in params) {
    if (params.hasOwnProperty(key)) {
      return false;
    }
  }
  return true;
};

/**
 *  将URL参数或form表单POST请求数据拼接成字符串，格式:name1=value1&name2=value2...
 * @param params
 * @returns
 */
function getParamString(params: ClientParam = {}): string {
  if (isEmptyParams(params)) {
    return '';
  }
  let data: string = '1=1';
  for (let name in params) {
    let value: string | string[] = params[name];
    if ('string' === typeof value) {
      data += `&${name}=${value}`;
      continue;
    }
    //参数值列表
    let values: string[] = value as string[];
    values.forEach((val, index) => {
      data += `&${name}=${val}`;
    });
  }
  data = data.replace('1=1&', '');
  data = encodeURI(data);
  return data;
}

/**
 * GET请求:用于查询数据
 * @param url 请求URL
 * @param params 请求参数
 * @returns
 */
export function httpGet(url: string, params: ClientParam = {}): Promise<ApiResult> {
  return new Promise((resolve, reject) => {
    const httpRequest = http.createHttp();
    if (!isEmptyParams(params)) {
      url += `?${getParamString(params)}`
    }
    httpRequest.request(url, {
      method: http.RequestMethod.GET,
      header: buildHeadersGet()
    }, (err, data) => {
      if (data) {
        tryExtractCookie(data);
      }
      handleResponseData(err, data, resolve, reject);
      httpRequest.destroy();
    });
  });
}

/**
 * POST请求:用于添加数据
 * @param url 请求URL
 * @param params 请求参数
 * @param isJson 请求体数据是否为JSON格式
 * @returns
 */
export function httpPost(url: string, params: ClientParam, isJson: boolean = false): Promise<ApiResult> {
  return new Promise((resolve, reject) => {
    const httpRequest = http.createHttp();
    httpRequest.request(url, {
      method: http.RequestMethod.POST,
      header: buildHeaders(isJson),
      extraData: isJson ? JSON.stringify(params) : getParamString(params)
    }, (err, data) => {
      if (data) {
        tryExtractCookie(data);
      }
      handleResponseData(err, data, resolve, reject);
      httpRequest.destroy();
    });
  });
}

/**
 * DELETE请求:用于删除数据
 * @param url 请求URL
 * @param params 请求参数
 * @returns
 */
export function httpDelete(url: string, params: ClientParam = {}): Promise<ApiResult> {
  return new Promise((resolve, reject) => {
    const httpRequest = http.createHttp();
    if (!isEmptyParams(params)) {
      url += `?${getParamString(params)}`
    }
    httpRequest.request(url, {
      method: http.RequestMethod.DELETE,
      header: buildHeadersGet()
    }, (err, data) => {
      if (data) {
        tryExtractCookie(data);
      }
      handleResponseData(err, data, resolve, reject);
      httpRequest.destroy();
    });
  });
}

/**
 * PUT请求:用于修改部分数据
 * @param url 请求URL
 * @param params 请求参数
 * @returns
 */
export function httpPut(url: string, params: ClientParam): Promise<ApiResult> {
  return new Promise((resolve, reject) => {
    const httpRequest = http.createHttp();
    httpRequest.request(url, {
      method: http.RequestMethod.PUT,
      header: buildHeaders(true),
      extraData: JSON.stringify(params)
    }, (err, data) => {
      if (data) {
        tryExtractCookie(data);
      }
      if (!err) {
        resolve(data.result as ApiResult);
      } else {
        reject(err);
      }
      httpRequest.destroy();
    });
  });
}

/**
 * 发送请求
 * @param url 请求URL
 * @param method 请求方式:GET|POST|DELETE|PUT
 * @param params 请求参数
 * @returns
 */
export function httpRequest(url: string, method: http.RequestMethod = http.RequestMethod.GET,
  params: ClientParam={}): Promise<ApiResult> {
  if (http.RequestMethod.GET === method) {
    return httpGet(url, params);
  } else if (http.RequestMethod.POST === method) {
    return httpPost(url, params);
  } else if (http.RequestMethod.DELETE === method) {
    return httpDelete(url, params)
  } else if (http.RequestMethod.PUT === method) {
    return httpPut(url, params)
  } else {
    return Promise.reject({ code: 100400, message: `不支持的请求方式【${method}】` })
  }
}

/**
 * 处理响应数据
 * @param err 错误对象
 * @param data 响应数据
 * @param resolve 成功
 * @param reject 失败
 * @returns
 */
function handleResponseData(err: object | undefined | null, data: object, resolve, reject): void {

  if (err) {
    reject(err);
    return;
  }
  let result: ApiResult = JSON.parse(data['result'] as string);
  let responseCode: number = data['responseCode'];
  if (400 === responseCode) {
    reject({ code: 400, message: '错误的请求,请检查请求URL及参数是否正确' });
    return;
  }
  let status = result.code;
  if (200 === responseCode && 200 === status) {
    resolve(result);
  } else {
    reject(result);
  }
}
