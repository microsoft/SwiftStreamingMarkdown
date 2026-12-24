//
//  Copyright (c) Microsoft Corporation. All rights reserved.
//  Licensed under the MIT License. See LICENSE in the project root for license information.
//

import Foundation
@testable import SwiftStreamingMarkdown
import XCTest

final class LatexInlineFragmenterTests: XCTestCase {

  func testSplitsAtTopLevelOperatorsAndKeepsOperatorOnPreviousFragment() {
    let latex = #"(a + b)^n = \sum_{k=0}^{n} \binom{n}{k} a^{n-k} b^k = a^n + n a^{n-1} b + \cdots + b^n"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"(a + b)^n ="#,
      #"\sum_{k=0}^{n} \binom{n}{k} a^{n-k} b^k ="#,
      #"a^n +"#,
      #"n a^{n-1} b +"#,
      #"\cdots +"#,
      #"b^n"#
    ])
  }

  func testSplitsAtTopLevelCommandBreakpoints() {
    let latex = #"\prod_{i=1}^{n} \frac{\alpha_i}{\delta_i} \cdot \frac{x_i^2}{z_i^4} \cdot \sum_{j=0}^{m} \binom{m}{j}"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"\prod_{i=1}^{n} \frac{\alpha_i}{\delta_i} \cdot"#,
      #"\frac{x_i^2}{z_i^4} \cdot"#,
      #"\sum_{j=0}^{m} \binom{m}{j}"#
    ])
  }

  func testDoesNotSplitInsideBracesOrGroups() {
    let latex = #"\left(1 + \frac{a - b}{c + d} + e\right) = f"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [
      #"\left(1 + \frac{a - b}{c + d} + e\right) ="#,
      #"f"#
    ])
  }

  func testDoesNotSplitAtUnarySign() {
    XCTAssertEqual(LatexInlineFragmenter.split(#"+v"#), [#"+v"#])
    XCTAssertEqual(LatexInlineFragmenter.split(#"-v"#), [#"-v"#])
  }

  func testReturnsOriginalLatexWhenNoBreakpointExists() {
    let latex = #"\frac{n(n+1)(2n+1)}{6}"#
    XCTAssertEqual(LatexInlineFragmenter.split(latex), [latex])
  }
}
