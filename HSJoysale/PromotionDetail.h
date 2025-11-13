//
//  PromotionDetail.h
//  HSJoysale
//
//  Created by HiatsoftMac1 on 27/06/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AppDelegate.h"
#import "BLMultiColorLoader.h"

@interface PromotionDetail : UIViewController<UITableViewDelegate,UITableViewDataSource,UIGestureRecognizerDelegate>{
    
    AppDelegate * delegate;

    IBOutlet UIView *MainView;
    IBOutlet UITableView *promoteDetailTableview;
    IBOutlet UIView *footerView;
    IBOutlet UIButton *repromoteBtn;
    UIButton *backBtn;
    
    NSMutableArray *productDetail;
    NSMutableArray *Transid;
    NSString * type;
}
- (IBAction)repromoteBtnTapped:(id)sender;

-(void)loadPromoteDetailValues:(NSMutableArray*)promoteDetailArray :(NSString*)pro_type;
-(void)loadPromoteValues:(NSString*)itemid;

@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;

@end
