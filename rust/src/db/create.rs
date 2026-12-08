use crate::sup::*;

#[flutter_rust_bridge::frb]
pub fn new_post(_uid: String, _recipe: String, _cap: String, _image: String) {
    // TODO: Implement post creation logic
}

#[flutter_rust_bridge::frb]
pub fn new_user(id: String, username: String, pic: String, bio: String, about: String) {
    let _user = User::new(id, username, pic, bio, about);
    // TODO: Implement user creation logic
}
