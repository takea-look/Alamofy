# Alamofy

## Final Objective
```swift
@Alamofy(baseUrl: "https://picsum.photos")
protocol TklApi {
    
    @GET("/v2/list")
    func getPictures(
        @Query("page") page: Int
    ) async throws -> [PictureResponse]
}
```
