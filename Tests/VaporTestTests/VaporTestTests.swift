import Testing
import VaporTesting

@testable import VaporTest

@Suite("App Tests")
struct VaporTestTests {
    @Test("Test OK route")
    func ok() async throws {
        try await withApp(configure: configure) { app in
            try await app.testing(method: .running).test(
                .GET, "ok",
                beforeRequest: { req in
                    // Inform the HTTP server that including compressed data is acceptable to enable the code path
                    req.headers.add(name: .acceptEncoding, value: "deflate")
                },
                afterResponse: { res async in
                    print(res.headers)
                    #expect(res.status == .ok)
                    // There should be no content-encoding header, because there's no content. Currently this will fail as the empty body has been deflate encoded.
                    #expect(res.headers[.contentEncoding] == [])
                    // The handler replys with an OK, no body should be present. But currently it will fail as the compressor will compress nothing which results in 8 bytes (presumably some sort of header for the compression format)
                    #expect(res.body.readableBytes == 0)
                })
        }
    }

    @Test
    func noContent() async throws {
        func configure(_ app: Application) {
            app.get("noContent") { req in
                Response(status: .noContent)
            }
        }
        try await withApp(configure: configure) { app in
            try await app.testing(method: .running).test(
                .GET, "noContent",
                beforeRequest: { req in
                    // Inform the HTTP server that including compressed data is acceptable to enable the code path
                    req.headers.add(name: .acceptEncoding, value: "deflate")
                },
                afterResponse: { res async in
                    print(res.headers)
                    #expect(res.status == .ok)
                    // There should be no content-encoding header, because there's no content. Currently this will fail as the empty body has been deflate encoded.
                    #expect(res.headers[.contentEncoding] == [])
                    // The handler replys with an OK, no body should be present. But currently it will fail as the compressor will compress nothing which results in 8 bytes (presumably some sort of header for the compression format)
                    #expect(res.body.readableBytes == 0)
                })
        }
    }
}
