use leptos::prelude::*;
use leptos_axum::{LeptosRoutes, generate_route_list};
use leptos_router::{
    components::{Route, Router, Routes},
    path,
};

#[component]
fn Row(index: u32) -> impl IntoView {
    view! {
        <li class="item">
            <span>"Item " {index}</span>
            <b>{index * 3}</b>
        </li>
    }
}

#[component]
fn Home() -> impl IntoView {
    view! {
        <h1>"Items"</h1>
        <ul>{(0..1000u32).map(|index| view! { <Row index=index /> }).collect_view()}</ul>
    }
}

#[component]
fn App() -> impl IntoView {
    view! {
        <Router>
            <Routes fallback=|| "Not found">
                <Route path=path!("/") view=Home />
            </Routes>
        </Router>
    }
}

fn shell(options: LeptosOptions) -> impl IntoView {
    view! {
        <!DOCTYPE html>
        <html lang="en">
            <head>
                <meta charset="utf-8" />
                <title>"SSR benchmark"</title>
                <HydrationScripts options />
            </head>
            <body>
                <App />
            </body>
        </html>
    }
}

fn required_env(name: &str) -> String {
    match std::env::var(name) {
        Ok(value) => value,
        Err(_) => panic!("missing required environment variable {name}"),
    }
}

#[tokio::main]
async fn main() {
    let options = LeptosOptions::builder().output_name("bench-leptos").build();
    let routes = generate_route_list(App);
    let app = axum::Router::new()
        .leptos_routes(&options, routes, {
            let options = options.clone();
            move || shell(options.clone())
        })
        .with_state(options);
    let address = format!("{}:{}", required_env("HOST"), required_env("PORT"));
    let listener = tokio::net::TcpListener::bind(address).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}
