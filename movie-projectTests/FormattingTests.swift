//
//  FormattingTests.swift
//  movie-projectTests
//
//  Created by Hamzhya on 17/12/2026.
//  Copyright © 2026 Hamzhya. All rights reserved.
//

import Foundation
import Testing
@testable import movie_project

struct FormattingTests {
    /// Cek rating dibulatin jadi 1 angka desimal.
    @Test func ratingUsesOneDecimalPlace() {
        #expect(TextFormatting.rating(7) == "7.0")
        #expect(TextFormatting.rating(8.26) == "8.3")
    }

    /// Cek tahun diambil 4 karakter pertama, kalo kosong jadi strip.
    @Test func yearTakesFirstFourCharacters() {
        #expect(TextFormatting.year("2024-05-01") == "2024")
        #expect(TextFormatting.year(nil) == "—")
        #expect(TextFormatting.year("20") == "—")
    }

    /// Cek angka gede dikasih pemisah ribuan.
    @Test func compactCountUsesThousandsSeparator() {
        #expect(TextFormatting.compactCount(1234) == "1,234")
        #expect(TextFormatting.compactCount(42) == "42")
    }

    /// Cek label page valid, kalo page 0 hasilnya nil.
    @Test func pageLabelIsNilForInvalidPages() {
        #expect(TextFormatting.page(1, of: 3) == "PAGE 1 OF 3")
        #expect(TextFormatting.page(0, of: 3) == nil)
        #expect(TextFormatting.page(1, of: 0) == nil)
    }

    /// Cek durasi film jadi format jam menit.
    @Test func runtimeFormatsHoursAndMinutes() {
        #expect(TextFormatting.runtime(125) == "2h 05m")
        #expect(TextFormatting.runtime(45) == "45m")
        #expect(TextFormatting.runtime(0) == nil)
        #expect(TextFormatting.runtime(nil) == nil)
    }

    /// Cek jumlah vote ditambahin teks votes.
    @Test func voteCountAddsVotesSuffix() {
        #expect(TextFormatting.voteCount(1234) == "1,234 votes")
    }

    /// Cek rating review dibulatin jadi format x/10.
    @Test func reviewRatingRoundsToWholeNumber() {
        #expect(TextFormatting.reviewRating(7.4) == "7/10")
        #expect(TextFormatting.reviewRating(nil) == nil)
    }

    /// Cek tanggal ISO diubah jadi format tanggal yang enak dibaca.
    @Test func dateFormatsISOString() {
        #expect(TextFormatting.date("2026-12-17T07:30:00.000Z") == "Dec 17, 2026")
        #expect(TextFormatting.date("not-a-date") == nil)
        #expect(TextFormatting.date(nil) == nil)
    }

    /// Cek inisial nama diambil dari 2 kata pertama.
    @Test func initialsUsesFirstTwoWords() {
        #expect(TextFormatting.initials("Hamzhya Salsatinnov Hairy") == "HS")
        #expect(TextFormatting.initials("") == "?")
    }

    /// Cek HTML di konten review dibersihin jadi teks biasa.
    @Test func reviewPlainContentStripsHTML() {
        let review = TestFixtures.review(
            content: "<p>Hello <b>world</b></p><p>Next<br/>line &amp; more</p>"
        )

        #expect(review.plainContent == "Hello world\n\nNext\nline & more")
    }

    /// Cek nama review fallback ke author kalo detail user kosong.
    @Test func reviewDisplayNameFallsBackToAuthor() {
        let review = TestFixtures.review(
            author: "fallback",
            authorName: nil,
            includeAuthorDetails: false
        )

        #expect(review.displayName == "fallback")
    }
}
