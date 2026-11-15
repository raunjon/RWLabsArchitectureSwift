//
//  StatesView.swift
//  RWLabsArchitecture
//
//  A ComponentView that switches between loading, error and loaded content
//

import SwiftUI

// MARK: - StatesView

/// A `ComponentView` that picks its `content` from the model's loading and
/// error state.
///
/// Conformers provide `view` (the loaded UI). `content` shows `loadingView`
/// while `model.isLoading`, `errorView` while `model.error` is set, and
/// `view` otherwise. Both `loadingView` and `errorView` have defaults; declare
/// either one on the conformer to replace it.
///
/// ```swift
/// struct LeadsView: RoutableView, StatesView {
///     @ObservedObject var model: LeadsModel
///
///     var view: some View {
///         List(model.leads) { LeadRow(lead: $0) }
///     }
/// }
/// ```
///
/// - Note: Loading takes precedence over errors, and both replace `view`
///   entirely. A screen that loads more pages into content already on screen
///   should show its own inline indicator instead of relying on `content`.
public protocol StatesView: ComponentView {
    /// The view shown while `model.isLoading`
    associatedtype LoadingContent: View
    /// The view shown while `model.error` is set
    associatedtype ErrorContent: View
    /// The view shown once loading finishes without an error
    associatedtype LoadedContent: View

    @ViewBuilder var loadingView: LoadingContent { get }
    @ViewBuilder var errorView: ErrorContent { get }
    @ViewBuilder var view: LoadedContent { get }
}

// MARK: - Defaults

public extension StatesView {
    /// `loadingView`, `errorView` or `view`, depending on the model's state
    @ViewBuilder
    var content: some View {
        if model.isLoading {
            loadingView
        } else if model.error.exists {
            errorView
        } else {
            view
        }
    }

    /// A centered `ProgressView`
    @ViewBuilder
    var loadingView: some View {
        ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// A warning icon above the error's `localizedDescription`, centered
    @ViewBuilder
    var errorView: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(.red)
                .accessibilityHidden(true)

            Text(model.error?.localizedDescription ?? "Something went wrong.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
