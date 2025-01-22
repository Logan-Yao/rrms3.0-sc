require('dotenv').config();

const request = require("supertest");
const app = process.env.APP_URL;


let cookies = [];
beforeAll(async () => {
  const res = await request(app)
    .get('/login.jsp')
    .auth(process.env.RRMS_USERNAME, process.env.RRMS_PASSWORD);

  cookies = res.headers['set-cookie'];
});



describe(`/select.jsp test`, () => {



  it("select.jsp", async () => {

    const payload = {
      "id": "bf031312-9864-4604-8d36-8bb14209b40d"
    };

    const res = await request(app)
      .get('/select.jsp')
      .query({ TABLE_NAME: "rrms.users" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeTruthy();

    expect(res.body.data).toBeInstanceOf(Array);
    expect(res.body.data).toHaveLength(res.body.rowCount);
    expect(res.body.data.length).toBeLessThanOrEqual(1);

  });



  it("select.jsp", async () => {

    const payload = {
      "id": "00000000-0000-0000-0000-000000000000"
    };

    const res = await request(app)
      .get('/select.jsp')
      .query({ TABLE_NAME: "rrms.users" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeTruthy();

    expect(res.body.data).toBeInstanceOf(Array);
    expect(res.body.data).toHaveLength(res.body.rowCount);
    expect(res.body.data).toHaveLength(0);
  });


});




describe(`prohibited operation on fnd schema`, () => {

  const payload = {
    "id": "00000000-0000-0000-0000-000000000000"
  };

  it("insert.jsp", async () => {

    const res = await request(app)
      .get('/insert.jsp')
      .query({ TABLE_NAME: "fnd.table_xxxx" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeFalsy();
  });

  it("select.jsp", async () => {

    const res = await request(app)
      .get('/select.jsp')
      .query({ TABLE_NAME: "fnd.table_xxxx" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeFalsy();
  });

  it("update.jsp", async () => {

    const res = await request(app)
      .get('/update.jsp')
      .query({ TABLE_NAME: "fnd.table_xxxx" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeFalsy();
  });  

  it("delete.jsp", async () => {

    const res = await request(app)
      .get('/delete.jsp')
      .query({ TABLE_NAME: "fnd.table_xxxx" })
      .send(payload)
      .set('content-type', 'application/json')
      .set('Cookie', cookies)
      .expect(200)
      .expect("Content-Type", /json/);

    expect(res.body.success).toBeFalsy();
  });  

});