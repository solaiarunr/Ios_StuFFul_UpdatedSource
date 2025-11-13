//
//  SiteMaintenancePage.h
//  HSJoysale
//
//  Created by HTS-Product on 09/08/19.
//  Copyright © 2019 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SiteMaintenancePage : UIViewController{
    AppDelegate * delegate;

}
@property (retain, nonatomic) IBOutlet UIButton *closebtn;
- (IBAction)closeBtnTapped:(id)sender;
@property (retain, nonatomic) IBOutlet UIImageView *sitemaintenanceImgView;
@property (retain, nonatomic) IBOutlet UILabel *infoLbl;

@end

NS_ASSUME_NONNULL_END
