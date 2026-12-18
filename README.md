# Social Media Sign Up Screen & Validation

PSEB Mobile Development bootcamp • Muhammad Usman Siddique

A Flutter recreation of the Instagram sign-up screen for an educational assignment.
The interface uses a light, narrow card, a gradient camera mark, compact inputs,
and a blue call to action. It is responsive and scrolls on smaller phones.
This is an independent demo, not affiliated with Instagram or Meta.

## Run it
```sh
flutter pub get
flutter run -d chrome
flutter test
```
The repo includes a web platform shell. For a native Android shell, run
`flutter create --platforms=android --project-name instagram_signup_demo .`
in a copy before running on an Android emulator.

## Verify the form
- Submit blank fields or an invalid email; check the messages under the inputs.
- Use names of at least 3 characters and a password of at least 8 characters.
- Submit a different confirmation password to see the mismatch error.
- With other values valid, use `test@gmail.com` to trigger **User already exists**.
- Use `amina@example.com` instead to see **Account created**, then dismiss with **OK**.

The duplicate list is local and case-insensitive. No data is transmitted,
persisted, or used to create a real account. Sample inputs are fictional.
