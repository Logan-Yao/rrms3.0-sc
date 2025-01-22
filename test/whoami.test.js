require('dotenv').config();

const request = require("supertest");
const app = process.env.APP_URL;
const jsp = '/whoami.jsp'


let cookies = [];
beforeAll(async () => {
  const res = await request(app)
    .get('/login.jsp')
    .auth(process.env.RRMS_USERNAME, process.env.RRMS_PASSWORD);

  cookies = res.headers['set-cookie'];
});



describe(`${jsp} test`, () => {

  it("whoami 返回 email, user_id, organization_id", async () => {
    const res = await request(app)
      .get(jsp)
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.whoami.email).toBe(process.env.RRMS_USERNAME);
    expect(res.body.whoami.user_id).toHaveLength(36);
    expect(res.body.whoami.organization_id).toHaveLength(36);
  });

});

