//
//  WriteReviewPage.h
//  HSJoysale
//
//  Created by BTMani on 21/01/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "TPFloatRatingView.h"
#import "ACFloatingTextField.h"
#import "BLMultiColorLoader.h"
@class AppDelegate;
@interface WriteReviewPage : UIViewController<TPFloatRatingViewDelegate,UITextViewDelegate>
{
    AppDelegate * delegate;
    IBOutlet UILabel * titleLabel;
    IBOutlet UILabel * describtionLabel;
    IBOutlet TPFloatRatingView * ratingView;
    IBOutlet UILabel * titleHeaderLabel;
    IBOutlet UILabel * reviewHeaderLabel;
    IBOutlet UITextView * titleTextView;
    IBOutlet UITextView * reviewTextView;
    IBOutlet UIButton * submitButton;

    
    BOOL revieweditflag;


    NSMutableArray * reviewDetailArray;
}
-(void) reviewDetails:(NSMutableArray*)reviewArray editflag:(BOOL)editflag;
@property (retain, nonatomic) IBOutlet BLMultiColorLoader *multiColorLoader;
-(IBAction)submitButtonTapped:(id)sender;
@end
