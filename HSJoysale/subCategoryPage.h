//
//  subCategoryPage.h
//  HSJoysale
//
//  Created by HTS-Product on 25/07/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface subCategoryPage : UIViewController<UITableViewDataSource,UITableViewDelegate,UIGestureRecognizerDelegate,UITextFieldDelegate>{
    //Class declaration
    AppDelegate * delegate;
    //UI Declaration
    IBOutlet UIView *MainView;
    IBOutlet UITableView *listTableview;
    //Variable Declaration
    NSMutableArray * listArray;
    NSMutableArray *listMainArray;
    NSMutableArray *listTempArray;
    NSMutableDictionary * filterParams;
    NSString * selected_child_id;
    NSMutableArray * filterArray;

}
@property (nonatomic) int selectedIndex;
@property (nonatomic, strong) NSDictionary * categoryDict;
@property (nonatomic, strong) NSString * viewType;


@end

NS_ASSUME_NONNULL_END
