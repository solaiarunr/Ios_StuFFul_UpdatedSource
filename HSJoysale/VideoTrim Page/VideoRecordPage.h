//
//  VideoRecordPage.h
//  HSJoysale
//
//  Created by HTS-Installation on 13/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ICGVideoTrimmerView.h"

NS_ASSUME_NONNULL_BEGIN

@interface VideoRecordPage : UIViewController <ICGVideoTrimmerDelegate> {
    
    //Class Declaration
    AppDelegate * delegate;
    
    IBOutlet ICGVideoTrimmerView *videoTrimmer;
    IBOutlet UILabel *startTimeLbl;
    IBOutlet UILabel *endTimeLbl;
    
    
    //UI Dec
    UIButton *cancel;
    UIButton *nextButton;
    UIImageView *PlayImg;
    UIButton *BackButton;
    
    
//MARK: Changes by Arun
    CGFloat videoDuration;
    CGFloat StartTimeValue;
    CGFloat EndTimeValue;
    CGFloat videoPlaybackTime;
    float sec;
    
    UILabel *startTimeLabel;
    UILabel *EndTimeLabel;
    
    
}

//@property (nonatomic, assign) int *startTimeValue;
//@property (nonatomic, assign) int *TrimmerdTimeValue;
//@property (nonatomic, assign) int *EndTimeValue;

@end

NS_ASSUME_NONNULL_END
