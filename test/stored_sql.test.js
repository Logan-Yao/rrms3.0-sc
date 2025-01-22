require('dotenv').config();

const request = require("supertest");
const app = process.env.APP_URL;
const jsp = '/stored_sql.jsp'


let cookies = [];
beforeAll(async () => {
  const res = await request(app)
    .get('/login.jsp')
    .auth(process.env.RRMS_USERNAME, process.env.RRMS_PASSWORD);

  cookies = res.headers['set-cookie'];
});





describe(`${jsp} test`, () => {

  it("stored_sql.jsp", async () => {

    const payload = {
      "id":"188183be-2f37-439e-8faa-9fc0d4262623"
    };

    const res = await request(app)
      .get(jsp)
      .query({ SQL_ID: "get-substances-id" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

     expect(res.body.success).toBeTruthy();
     expect(res.body.data).toHaveLength(res.body.rowCount);
     expect(res.body.data.length).toBeLessThanOrEqual(1);

  });



  

});

