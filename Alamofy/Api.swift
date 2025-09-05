import Macro
import Alamofire

@Alamofy(baseUrl: "https://picsum.photos")
protocol TklApi {
    
    @GET("/v2/list")
    func getPictures() async throws -> [PictureResponse]
}


struct PictureResponse : Decodable {
    let id: String
    let author: String
    let width: Int
    let height: Int
    let url: String
    let download_url: String
}
