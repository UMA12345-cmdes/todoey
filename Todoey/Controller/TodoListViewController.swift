//
//  ViewController.swift
//  Todoey
//
//  Created by Philipp Muellauer on 02/12/2019.
//  Copyright © 2019 App Brewery. All rights reserved.
//

import UIKit
import CoreData

class TodoListViewController: UITableViewController {
//    var itemArray = [Item]()
    //    let defaults = UserDefaults.standard
    // let dataFilePath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("Items.plist")
    
    var itemArray = [ItemEntity]()
    var selectedCategory: CategoryEntity? {
        didSet {
            loadItems()
        }
    }

    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //locl read data
        //           if let item = defaults.array(forKey: "TodoListArray") as? [String]{
        //               itemArray = item
        //           }
        
        
        
//        let newItem =  Item()
//        newItem.title = "Find Me"
//        itemArray.append(newItem)
//        
//        let newItem1 =  Item()
//        newItem1.title = "Find Me1"
//        itemArray.append(newItem1)
//        
//        let newItem2 =  Item()
//        newItem2.title = "Find Me2"
//        itemArray.append(newItem2)
        
//        loadItems()
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return itemArray.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "TodoItemCell", for: indexPath)
        
        let item = itemArray[indexPath.row]
        
        cell.textLabel?.text = item.title
        
        cell.accessoryType = item.done==true ? .checkmark : .none
        
        
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        itemArray[indexPath.row].done = !itemArray[indexPath.row].done
        
        self.saveItems()
        
        tableView.deselectRow(at: indexPath, animated: true)
        
    }
    
    @IBAction func addButtonPressed(_ sender: UIBarButtonItem) {
        var txtField = UITextField()
        let alert = UIAlertController(title: "Add new today item", message: "", preferredStyle: .alert)
        let action = UIAlertAction(title: "Add", style: .default) { han in
            
           
            
            let newItem = ItemEntity(context: self.context)
            
//            let newItem = Item()
            newItem.title = txtField.text!
            newItem.done = false
            newItem.parentRelation = self.selectedCategory
            self.itemArray.append(newItem)
            
            //locl write data
            //  self.defaults.set(self.itemArray, forKey:"TodoListArray")
            //local write data another way
            self.saveItems()
            //local data end write
            self.tableView.reloadData()
            
        }
        alert.addTextField { alertTextFiled in
            alertTextFiled.placeholder = "Create new item"
            txtField = alertTextFiled
            
        }
        alert.addAction(action)
        present(alert, animated: true, completion: nil)
    }
    
    
//    func saveItems(){
//        let encoder = PropertyListEncoder()
//        do {
//            let data = try encoder.encode(itemArray)
//            try data.write(to: dataFilePath!)
//        } catch {
//            print(error)
//        }
//        
//        self.tableView.reloadData()
//        
//    }
    
//    func loadItems(){
//        if let data = try? Data(contentsOf: dataFilePath!){
//            let decoder = PropertyListDecoder()
//            
//            do {
//                itemArray = try decoder.decode([Item].self, from: data)
//            }catch{
//                print(error)
//            }
//        }
//    }
    
    func saveItems(){
        
        do {
            try context.save()
        } catch {
            print(error)
        }
        
        self.tableView.reloadData()
        
    }
    
    func loadItems(with request: NSFetchRequest<ItemEntity> = ItemEntity.fetchRequest(),predicate:  NSPredicate? = nil){
       
//        let request: NSFetchRequest<ItemEntity> = ItemEntity.fetchRequest()
        
        let categoryPredicate = NSPredicate(format: "parentRelation.name MATCHES %@", selectedCategory!.name!)
        if let additionalPredicate = predicate {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [categoryPredicate, additionalPredicate])
        } else{
            request.predicate = categoryPredicate
        }
        
            do {
              itemArray = try context.fetch(request)
            }catch{
                print(error)
            }
        tableView.reloadData()
        
    }
    
}

// Mark :- Search bar method
extension TodoListViewController: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        let request: NSFetchRequest<ItemEntity> = ItemEntity.fetchRequest()
        
        let predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchBar.text!)
        
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
       print("title is")
       loadItems(with: request,predicate: predicate)
        
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchBar.text?.count == 0{
            loadItems()
            DispatchQueue.main.async {
            searchBar.resignFirstResponder()
            }
        }
    }
}
