# Lab 11 Notes

## Part 1

**Q1
- Number: `price` (also `rating`, `stock`)
- List of strings: `tags`
- Nested object: `dimensions`
- List of objects: `reviews`

**Q2.
Status code: 404
Body: {"message":"Product with id '0' not found"}

## Part 2

**Q1
Dart decodes `10` as an `int`, and an `int` is not a `double`, so the cast
throws a TypeError. It is found at run time, not at compile time, because
`json['price']` has the type `dynamic` and the compiler cannot check it.
The fix is `(json['price'] as num).toDouble()`.

**Q2
- The file never changes, so the test gives the same result every time.
- It needs no internet and no server, so it is fast and works anywhere.

## Part 4

**Q1
When I leave the screen, BlocProvider closes the Cubit. When the answer
arrives 3 seconds later, `emit` is called on a closed Cubit and throws a
StateError ("Cannot emit new states after calling close"). `isClosed`
stops this.

**Q2
Two state objects with the same data are different objects, so they are
not equal. `ProductsLoaded([...])` would never match, but `isA` only
checks the type. To compare by value, I would add `==` and `hashCode`
to the state class (or use the `equatable` package).

## Part 5

**T15
I added `delay: 3000` to the search, searched `phone`, and right after
that searched `laptop`. Only the laptop results appeared. The phone
results never showed, because `restartable()` cancelled the old search.

## Checkpoint questions

**1
1. `String`: the response body, in `lib/data/product_api.dart` (`_get`).
2. `Map<String, dynamic>`: made by `jsonDecode`, also in `_get`.
3. `ProductPage` and `Product`: made by `fromJson` in
   `lib/models/product_page.dart` and `lib/models/product.dart`.
4. `ProductsLoaded` state: emitted in `lib/cubit/products_cubit.dart`.
5. `ProductTile`: drawn by the `switch` in `lib/screens/products_screen.dart`
   using `lib/widgets/product_tile.dart`.

**2
- Timeout (10 s): "The server is too slow. Please try again."
- No connection (`ClientException`): "No internet connection."
- Bad status code such as 404 or 500: "Server answered 404".
- Invalid JSON (`FormatException`): "The server sent data we cannot read."

All four become an `ApiException`. The Cubit turns it into
`ProductsError`, and the user sees the message with a Retry button.

**3
A Cubit is for simple actions where I just call a method. My product list
is a Cubit: `load()`, `refresh()` and `loadMore()` are plain method calls.
A Bloc is for when events need rules, like cancelling or ordering. My
search is a Bloc: a new `SearchSubmitted` event must cancel the old one,
and that needs an event transformer.

**4
When a new event arrives while the old handler is still waiting, it
cancels the old handler, and the old handler's late `emit` is ignored.
With the default transformer, both searches would run, and the slower
one could finish last. The user could search `laptop` and then see
`phone` results.

**5
- Testing: a widget that calls the network cannot be tested without
  internet. With the API in one class, tests use a `MockClient`.
- Safety and changes: a Map has no types, so a wrong key or type crashes
  at run time. If the server address or format changes, I fix one place
  (the service and the models), not every screen.