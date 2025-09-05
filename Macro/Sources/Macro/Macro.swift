// The Swift Programming Language
// https://docs.swift.org/swift-book

/// A macro that produces both a value and a string containing the
/// source code that generated the value. For example,
///
///     #stringify(x + y)
///
/// produces a tuple `(x + y, "x + y")`.
@freestanding(expression)
public macro stringify<T>(_ value: T) -> (T, String) = #externalMacro(module: "Macros", type: "StringifyMacro")

@attached(peer, names: suffixed(AFImpl))
public macro Alamofy(baseUrl: String) = #externalMacro(
    module: "Macros",
    type: "AFApiMacro"
)

@attached(peer)
public macro GET(_ path: String) = #externalMacro(
    module: "Macros",
    type: "EmptyMacro"
)

@freestanding(expression)
public macro alamofyCreate<T>(_ api: T.Type) -> T = #externalMacro(
    module: "Macros",
    type: "AlamofyCreateMacro"
)
