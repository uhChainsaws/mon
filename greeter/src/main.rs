use tiny_http::{Response, Server};

const PORT: u16 = 3000;

fn main() {
    let server = Server::http(format!("0.0.0.0:{PORT}")).unwrap();
    println!("connect to http://localhost:{PORT}");
    for request in server.incoming_requests() {
        let response_result =
            request.respond(Response::from_string("Hello World!"));
        if let Err(err) = response_result {
            println!("[ERROR: {err}]")
        }
    }
}
