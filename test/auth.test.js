require('dotenv').config();

const request = require("supertest");
const app = process.env.APP_URL;


describe(`auth test(login)`, () => {

  const jsp = '/login.jsp'

  it("没有用户名密码的话，返回 HTTP 401", async () => {
    const res = await request(app)
      .get(jsp)
      .expect(401);
  });

  it("输入用户名／密码错误的话，返回 HTTP 401", async () => {
    const res = await request(app)
      .get(jsp)
      .auth("guest@abc.com", "")
      .expect(401);
  });

  it("输入用户名和密码正确的话，login成功", async () => {
    const res = await request(app)
      .get(jsp)
      .auth(process.env.RRMS_USERNAME, process.env.RRMS_PASSWORD)
      .expect("Content-Type", /json/)
      .expect(200);

    expect(res.body.whoami.email).toBe(process.env.RRMS_USERNAME);
  });

});


describe(`auth test(logout)`, () => {

  it("任何情况下可以logout", async () => {
    const res = await request(app)
      .get("/logout.jsp")
      .expect("Content-Type", /json/)
      .expect(200);

    expect(res.body.success).toBeTruthy();
  });

});


describe(`auth test(forgot-pass)`, () => {

  it("/forgot-pass.jsp", async () => {

    const payload = {
      "email": "yaoliguo@hotmail.com"
    };

    const res = await request(app)
      .post('/forgot-pass.jsp')
      .send(payload)
      .set('content-type', 'application/json')
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeTruthy();
    expect(res.body.data).toBeTruthy();

  });

});


describe(`auth test(rest-pass)`, () => {

  it("/rest-pass.jsp", async () => {

    const payload = {
      "email": "yaoliguo@hotmail.com",
      "verification_code": "308532",
      "new_password": "new pass word"
    }

    const res = await request(app)
      .post('/rest-pass.jsp')
      .send(payload)
      .set('content-type', 'application/json')
      .expect(500)
      .expect("Content-Type", /json/);

    expect(res.body.success).not.toBeTruthy();
    expect(res.body.data).not.toBeTruthy();
  });

});
