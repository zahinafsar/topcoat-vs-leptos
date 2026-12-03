use topcoat::{
    Result,
    context::Cx,
    router::{module_router, page},
    view::{View, component, view},
};

#[tokio::main]
async fn main() {
    topcoat::start(module_router!().build()).await.unwrap();
}

#[page]
async fn home(cx: &Cx) -> Result<impl View> {
    Ok(view! {
        <!DOCTYPE html>
        <html lang="en">
            <head>
                <meta charset="utf-8">
                <title>"SSR benchmark"</title>
            </head>
            <body>
                <h1>"Items"</h1>
                <ul>
                    for index in 0..1000u32 {
                        row(index: index)
                    }
                </ul>
            </body>
        </html>
    })
}

#[component]
async fn row(cx: &Cx, index: u32) -> Result<impl View> {
    Ok(view! {
        <li class="item">
            <span>"Item " (index)</span>
            <b>(index * 3)</b>
        </li>
    })
}
