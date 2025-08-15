//
//  NetworkError.swift
//  ribbons
//
//  Created by Jessica Rodrigues on 07/08/25.
//

import Foundation

enum NetworkErrors : Error {
    case invalidURL
    case invalidServiceResponse
    case generalError
    case authenticationError
}
