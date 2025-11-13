//
//  SearchResult.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 15/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CHTCollectionViewWaterfallLayout.h"
#import "BLMultiColorLoader.h"

@class AppDelegate;

@interface SearchResult : UIViewController<CLLocationManagerDelegate,UIGestureRecognizerDelegate,UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate>{
    
    //Class object declaration
    AppDelegate * delegate;
    
    //Variable declaration
    NSMutableArray * advanceSearchArray;
    NSMutableArray * homePageArray;
    
    UITableView * searchHistoryTable;
    
    //UI Declaration
    UIView *loadingErrorViewBG;
    UIRefreshControl * refreshControl;
    UITextField * searchTF;
}

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
@end


