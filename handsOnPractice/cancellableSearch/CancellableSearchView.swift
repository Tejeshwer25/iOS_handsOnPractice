//
//  CancellableSearchView.swift
//  handsOnPractice
//
//  Created by Tejeshwer Singh on 30/11/25.
//

import SwiftUI

let searchDB = [
    "Apple",
    "Banana",
    "Orange",
    "Mango",
    "Pineapple",
    "Strawberry",
    "Blueberry",
]

struct CancellableSearchView: View {
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>? = nil
    @State private var searchResults: [String] = []
    
    var body: some View {
        VStack {
            TextField("Search...", text: $searchText)
                .padding()
                .border(Color.gray)
                .padding()
                .onChange(of: searchText) { _, newValue in
                    self.fetchSearchResults(newValue)
                }
            
            ForEach(searchResults, id: \.self) { result in
                Text(result)
            }
        }
    }
    
    func fetchSearchResults(_ newValue: String) {
        self.searchTask?.cancel()
        
        self.searchTask = Task(name: "Search_\(newValue)") { [text = newValue] in
            do {
                try await Task.sleep(nanoseconds: 200_000_000)
                
                if !Task.isCancelled {
                    self.searchResults = await searchValue(text)
                } else {
                    print("Task was cancelled: \(Task.name ?? "no_name")")
                }
            } catch {
                print("Debouncing Error: \(error.localizedDescription)")
            }
        }
    }
    
    func searchValue(_ text: String) async -> [String] {
        let searchValues = await mockSearchAPI(searchCharacters: text)
        
        return searchValues
    }
    
    func mockSearchAPI(searchCharacters: String) async -> [String] {
        do {
            try await Task.sleep(nanoseconds: 500_000_000)
            let res = searchDB
                .filter {
                    $0.lowercased().contains(searchCharacters.lowercased())
                }
            
            return res
        } catch {
            return []
        }
    }
}

/*

 Q) What changed in your mental model about concurrency after today?
 A)
 
 Q) How does cancellation work “automatically” in structured concurrency?
 A) Basically in structured concurrency cancellation does not work automatically in a way that task cancels automatically if no more needed. But what happens is that if the task that hosts sub-tasks, lets take example of task groups.
    In TaskGroup if the main task that contains the groups is cancelled all other tasks are cancelled on their own.
 
 Q) What real-world features use cancellation?
 A) Search, Download tasks, upload tasks, payment updates, etc
 
*/


#Preview {
    CancellableSearchView()
}
