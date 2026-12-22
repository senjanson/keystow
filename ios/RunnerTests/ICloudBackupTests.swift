import XCTest

@testable import Runner

final class ICloudBackupTests: XCTestCase {
  private var root: URL!
  private var directory: URL { root.appendingPathComponent("Documents/backups", isDirectory: true) }

  override func setUpWithError() throws {
    root = FileManager.default.temporaryDirectory
      .appendingPathComponent("icloud-\(UUID().uuidString)", isDirectory: true)
  }

  override func tearDownWithError() throws {
    try? FileManager.default.removeItem(at: root)
  }

  func testWriteCreatesDirectoryAndKeepsContent() throws {
    let data = Data([1, 2, 3])
    try ICloudBackup.write(data, fileName: "a.pvbak", to: directory)
    XCTAssertEqual(try Data(contentsOf: directory.appendingPathComponent("a.pvbak")), data)
    XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: directory.path), ["a.pvbak"])
  }

  func testRejectsNamesOutsideTheBackupDirectory() {
    for name in ["../a.pvbak", "x/a.pvbak", ".a.pvbak", "a.txt", ""] {
      XCTAssertThrowsError(try ICloudBackup.write(Data(), fileName: name, to: directory), name)
    }
    XCTAssertFalse(FileManager.default.fileExists(atPath: root.path))
  }

  func testWriteFailureIsThrown() throws {
    try Data().write(to: root)  // 目录的位置上是个文件，建不了目录
    XCTAssertThrowsError(try ICloudBackup.write(Data([1]), fileName: "a.pvbak", to: directory))
  }

  func testMissingAndPlaceholderStates() throws {
    XCTAssertEqual(ICloudBackup.uploadState(fileName: "a.pvbak", in: directory), .missing)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    try Data().write(to: directory.appendingPathComponent(".a.pvbak.icloud"))
    XCTAssertEqual(ICloudBackup.uploadState(fileName: "a.pvbak", in: directory), .uploaded)
  }

  func testWrittenButNotUploadedIsNotReportedAsUploaded() throws {
    try ICloudBackup.write(Data([1]), fileName: "a.pvbak", to: directory)
    XCTAssertEqual(ICloudBackup.uploadState(fileName: "a.pvbak", in: directory), .uploading)
  }

  func testStateFromUploadError() {
    func cocoa(_ code: Int) -> NSError { NSError(domain: NSCocoaErrorDomain, code: code) }
    XCTAssertEqual(ICloudBackup.state(isUploaded: true, error: nil), .uploaded)
    XCTAssertEqual(ICloudBackup.state(isUploaded: false, error: nil), .uploading)
    XCTAssertEqual(
      ICloudBackup.state(isUploaded: false, error: cocoa(NSUbiquitousFileNotUploadedDueToQuotaError)),
      .quotaExceeded)
    XCTAssertEqual(
      ICloudBackup.state(isUploaded: false, error: cocoa(NSUbiquitousFileUbiquityServerNotAvailable)),
      .uploading)
    XCTAssertEqual(ICloudBackup.state(isUploaded: false, error: cocoa(1)), .failed)
    XCTAssertEqual(
      ICloudBackup.state(
        isUploaded: false,
        error: NSError(domain: "other", code: NSUbiquitousFileNotUploadedDueToQuotaError)),
      .failed)
  }
}
