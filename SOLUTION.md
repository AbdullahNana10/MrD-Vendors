# Key design decisions

The app follows the MVVM architecture, so that the UI is separated from the business logic. The Views are responsible for displaying the screens, the ViewModels handle the screen state and user interactions, and the Services handle things like API requests, Google Places and Keychain storage. The Repository sits between the ViewModels and the data sources, managing how vendor data is retrieved and saved.

I've also used dependency injection, which means the dependencies are injected into the components of creating their own instances. For example, the VendorListViewModel receives the VendorRepository, so it doesn't need to know where the data comes from. This makes the code easier to maintain and allows different implementations to be used when testing.

I've also kept the models separate from the UI. The Vendor and Place models define the data used throughout the app, while the repository handles retrieving and saving vendors. This keeps each part focused on its own responsibility and makes it easier to add new functionality without affecting everything else.

# Trade-Offs Made

I chose to use MVVM with a repository and service layer because I wanted to keep the code organised and avoid putting too much logic into the SwiftUI views. I also used protocols for things like the repository, Keychain and Places service. This introduces more files and abstractions but it gives the app more structure and separates concerns.

For local storage, I decided to use JSON to cache the vendor data. This means the app can still display previously loaded vendors if there's no internet connection. It's a fairly simple solution that works well for this project, although for a larger application with more complex data, I'd probably consider using Core Data or SwiftData instead.

I have also made use of the repository pattern to manage networking. It adds another layer to the architecture of the app but it centralises data access and merging which lightens the load for the ViewModels.
