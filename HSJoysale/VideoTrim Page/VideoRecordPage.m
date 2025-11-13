//
//  VideoRecordPage.m
//  HSJoysale
//
//  Created by HTS-Installation on 13/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import "VideoRecordPage.h"
#import "PKImagePickerViewController.h"
#import "ICGVideoTrimmerView.h"
#import <AVFoundation/AVFoundation.h>
#import "AppDelegate.h"
#import "AddProductDetails.h"
#import <AVKit/AVKit.h>
#import <MobileCoreServices/MobileCoreServices.h>
#import "coverImageViewController.h"
#import "INTVideoTrimViewController.h"


@interface VideoRecordPage () <UINavigationControllerDelegate,ICGVideoTrimmerDelegate>

@property (nonatomic, strong) AVPlayer *player;
@property (nonatomic, strong) AVPlayerLayer *playerLayer;

@property (assign, nonatomic) BOOL isPlaying;

@property (strong, nonatomic) AVPlayerItem *playerItem;

@property (strong, nonatomic) NSTimer *playbackTimeCheckerTimer;
@property (assign, nonatomic) CGFloat videoPlaybackPosition;

//@property (weak, nonatomic) IBOutlet ICGVideoTrimmerView *trimmerView;
//@property (weak, nonatomic) IBOutlet UIButton *trimButton;
//@property (weak, nonatomic) IBOutlet UIView *videoPlayer;
//@property (weak, nonatomic) IBOutlet UIView *videoLayer;

//@property(nonatomic,strong) ICGVideoTrimmerView *trimmerView;

@property (strong, nonatomic) NSString *tempVideoPath;
@property (strong, nonatomic) AVAssetExportSession *exportSession;
@property (strong, nonatomic) AVAsset *asset;

@property (assign, nonatomic) CGFloat startTime;
@property (assign, nonatomic) CGFloat stopTime;

@property (assign, nonatomic) BOOL restartOnPlay;


//to submit
@property(nonatomic,strong) UIImage *selectedImage;
@property (assign, nonatomic) BOOL isTrim;


@end

@implementation VideoRecordPage


- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleLightContent;
}

//MARK: changes by arun
- (void)viewWillAppear:(BOOL)animated{
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(applicationDidEnterBackground:)
                                                 name:UIApplicationDidEnterBackgroundNotification
                                               object:nil];
    
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    
    
    
    self.tempVideoPath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"tmpMov.mp4"];
    
    self.isTrim = false;
    
    [self ConfigUI];
    NSLog(@"self.playerItem.status %ld",(long)self.playerItem.status);
    
}

// MARK: Changes by ARUN
- (void)viewDidDisappear:(BOOL)animated
{
    [self.player pause];
}

- (void)LoadVideoView{
    
    UIView *VideoView = [[UIView alloc] init];
    [VideoView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    
    [self.view addSubview:VideoView];
    //
    // Create AVPlayer
    self.player = [AVPlayer playerWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
    
    NSLog(@"VODURL-->%@",delegate.SelectVideoURL);
    // Create AVPlayerLayer
    self.playerLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
    
    
    
    [_playerLayer setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight)];
    
    
    //    [VideoView.layer addSublayer:self.playerLayer];
    [self.view.layer addSublayer:self.playerLayer];
    
    //    // Play the video
    //    [self.player play];
    //
    //
    //    self.isPlaying = YES;
    
    //    [self.view bringSubviewToFront:self.trimmerView];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOnVideoLayer:)];
    [VideoView addGestureRecognizer:tap];
    
    //    self.videoPlaybackPosition = 0;
    
    [self tapOnVideoLayer:tap];
    
    // Trimmer Config -1
    
    //    self.asset = [AVAsset assetWithURL:delegate.SelectVideoURL];
    //
    //    self.videoPlaybackPosition = 0;
    //
    //    [self tapOnVideoLayer:tap];
    //
    //        [videoTrimmer setFrame:CGRectMake(30, (self.view.frame.size.height - 150), (delegate.windowWidth/2) + 50, 50)];
    //    //    [self.view addSubview:videoTrimmer];
    //        [VideoView addSubview:videoTrimmer];
    //        [self.view bringSubviewToFront:VideoView];
    //        [videoTrimmer setAssetValue:self.asset];
    //
    //    // set properties for trimmer view
    //    [videoTrimmer setThemeColor:[UIColor lightGrayColor]];
    //    [videoTrimmer setAssetValue:self.asset];
    //    [videoTrimmer setShowsRulerView:YES];
    //    [videoTrimmer setRulerLabelInterval:10];
    //    [videoTrimmer setTrackerColor:[UIColor cyanColor]];
    //    [videoTrimmer setDelegate:self];
    //
    //    // important: reset subviews
    //    [videoTrimmer resetSubviews];
    
    
    
    //Trimmer Config - 2
    
//    NSTimeInterval durationInSeconds = CMTimeGetSeconds(self.player.currentItem.duration);
//    NSInteger durationInMilliseconds = (NSInteger)(durationInSeconds * 1000);
//    NSString *getVideoSec = [NSString stringWithFormat:@"%.0ld", (long)durationInMilliseconds];
//
//    NSLog(@"get Duration-->%@",getVideoSec);
    
    self.asset = [AVAsset assetWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
    
    NSLog(@"duration %f", CMTimeGetSeconds(self.asset.duration));
    
    CGFloat assetDuration = CMTimeGetSeconds(self.asset.duration);
    
    
    
    //add timer 
    
    
    [videoTrimmer setFrame:CGRectMake(30, (delegate.windowHeight - 180), (delegate.windowWidth - 60), 50)];
    //    [self.view addSubview:videoTrimmer];
    [VideoView addSubview:videoTrimmer];
    [self.view bringSubviewToFront:VideoView];
//    [videoTrimmer setAssetValue:self.asset];
    [videoTrimmer setAssetValue:self.asset];
    
    [videoTrimmer setThemeColor:[UIColor clearColor]];
    [videoTrimmer setMinLength:3];
    //MARK: changes by ARUN
    CGFloat maxVideoLength = [delegate.video_max_size floatValue];
    [videoTrimmer setMaxLength:assetDuration < maxVideoLength ? assetDuration : maxVideoLength];
    [videoTrimmer setBorderWidth:5];
    [videoTrimmer setThemeColor:[UIColor clearColor]];
    [videoTrimmer hideTracker:TRUE];
    [videoTrimmer setDelegate:self];
    
    
    
    
   
    
    
    
    
    
//    [EndTimeLabel setText: [NSString stringWithFormat:@"%.2f",CMTimeGetSeconds(EndTimeVal)]];
    
   
    

//        [videoTrimmer setLeftThumbImage:[UIImage imageNamed:@"video_slider_image"]];
//        [videoTrimmer setRightThumbImage:[UIImage imageNamed:@"video_slider_image"]];
    // important: reset subviews
    [videoTrimmer resetSubviews];
    ////
    
    
}

- (void)applicationDidEnterBackground:(NSNotification *)notification {
    // Your implementation when the application enters the background
    [self.player pause];
    [self stopPlaybackTimeChecker];
    [PlayImg setHidden:NO];
    self.isPlaying = false;
}



- (void)ConfigUI{
    
    [self.view setBackgroundColor:[UIColor blackColor]];
    [self LoadVideoView];
    cancel = [[UIButton alloc]init];
    if (is_iPhoneX) {
        [cancel setFrame:CGRectMake(0,30,45,34)];
    }else{
        [cancel setFrame:CGRectMake(0,25,45,34)];
    }
    cancel.imageEdgeInsets = UIEdgeInsetsMake(5, 0, 8, 0);
    [cancel.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [cancel setImage:[UIImage imageNamed:@"takeclose.png"] forState:UIControlStateNormal];
    [cancel addTarget:self action:@selector(cancel:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:cancel];
    
    
    nextButton = [[UIButton alloc]init];
    [nextButton setFrame:CGRectMake(delegate.windowWidth-100,delegate.windowHeight-75,95,50)];
    [nextButton setTitle:[delegate.languageDict objectForKey:@"next"] forState:UIControlStateNormal];
    [nextButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [nextButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [nextButton addTarget:self action:@selector(nextButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [nextButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [self.view addSubview:nextButton];
    
    
    BackButton = [[UIButton alloc]init];
    [BackButton setFrame:CGRectMake(5,delegate.windowHeight-75,100,50)];
    [BackButton setTitle:[delegate.languageDict objectForKey:@"back"] forState:UIControlStateNormal];
    [BackButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [BackButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [self.view addSubview:BackButton];
    [BackButton addTarget:self action:@selector(backbtnAct:) forControlEvents:UIControlEventTouchUpInside];
    
    
    
    PlayImg = [[UIImageView alloc]init];
    [PlayImg setFrame:CGRectMake((delegate.windowWidth/2)-20,(delegate.windowHeight/2)-20, 40, 40)];
    [PlayImg setImage:[UIImage imageNamed:@"Play.png"]];
    [PlayImg setContentMode:UIViewContentModeScaleAspectFill];
    [self.view addSubview:PlayImg];
    
    
    //Add Time Label
    //MARK: Changes by arun
    
    startTimeLabel = [[UILabel alloc]init];
    [startTimeLabel setFrame:CGRectMake(15, (delegate.windowHeight - 115), 40, 30)];
    [startTimeLabel setTextColor:[UIColor whiteColor]];
    [startTimeLabel setTextAlignment:NSTextAlignmentCenter];
    [startTimeLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    startTimeLabel.layer.borderWidth = 1.0; // Set the border width as needed
    startTimeLabel.layer.borderColor = [UIColor grayColor].CGColor; // Set the border color
    [self.view addSubview:startTimeLabel];
    
    
    EndTimeLabel = [[UILabel alloc]init];
    [EndTimeLabel setFrame:CGRectMake(delegate.windowWidth - 60, (delegate.windowHeight - 115), 40, 30)];
    [EndTimeLabel setTextColor:[UIColor whiteColor]];
    [EndTimeLabel setTextAlignment:NSTextAlignmentCenter];
    [EndTimeLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    EndTimeLabel.layer.borderWidth = 1.0; // Set the border width as needed
    EndTimeLabel.layer.borderColor = [UIColor grayColor].CGColor; // Set the border color
    [self.view addSubview:EndTimeLabel];
    
    
    //add time value
    
   //MARK: changes by ARUN
//    CMTime time = CMTimeMakeWithSeconds([delegate.video_max_duration floatValue], self.asset.duration.timescale);
//        videoDuration = roundf(CMTimeGetSeconds(time));
    CGFloat assetDuration = CMTimeGetSeconds(self.asset.duration);
//    NSInteger totalSeconds = [delegate.video_max_size integerValue]; // Replace this with your actual number of seconds
    
    NSInteger Duration = assetDuration < [delegate.video_max_size integerValue] ? assetDuration : [delegate.video_max_size integerValue];

    NSInteger minutes = Duration / 60;
    NSInteger seconds = Duration % 60;

//
//    NSInteger seconds = (NSInteger)videoDuration % 60;
//    NSInteger minutes = ((NSInteger)videoDuration / 60) % 60;
    
    [EndTimeLabel setText:[NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)seconds]];
    
    [startTimeLabel setText: @"00:00"];
    
    
//    [startTimeLbl setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
//    [startTimeLbl.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    
    
    
    //    [self.view bringSubviewToFront:self.trimmerView];
    
    
}




// Get Trimed video duration.
- (CGFloat)getVideoDuration {
    
    return self.stopTime - self.startTime;
}


-(void) nextButtonTapped:(id) sender{
    
    if (self.isTrim){
        dispatch_async(dispatch_get_main_queue(), ^{
            [self trimVideo];
        });
    }else{
        UIImage *thumbnailImage = [self generateThumbnailImage:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
        
        //                        delegate.selectedImageArray = thumbnailImage;
        
        //        [delegate.selectedImageArray addObject:thumbnailImage];
//        delegate.ThumbImageURL = thumbnailImage;
        
        
        NSLog(@"thumb-->%@",thumbnailImage);
        
//        [self submitVideoAct];
        [self nextPage];
    }
    
}

-(IBAction)backbtnAct:(id)sender{
    [self.player pause];
    
    UIAlertController *alert = [UIAlertController
                                alertControllerWithTitle:nil
                                message:[delegate.languageDict objectForKey:@"product_discard_alert"]
                                preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
    dispatch_async(dispatch_get_main_queue(), ^{
        PKImagePickerViewController *imagePikcer = [[PKImagePickerViewController alloc]init];
        imagePikcer.isformVideoRecord = YES;
        [self.navigationController pushViewController:imagePikcer animated:true];
        delegate.SelectVideoURL = @"";
        delegate.remove_video = @"";
        delegate.ThumbImageURL = nil;
        delegate.VideoUploadType = @"";
    });
    }];
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
                                   //Handle no, thanks button
                               }];
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
}

-(IBAction)cancel:(id)sender{
    [self.player pause];
//    [self.navigationController popViewControllerAnimated:NO];
    
    NSString * msg;
    
    msg = [delegate.languageDict objectForKey:@"product_discard_alert"];
  
    
    UIAlertController * alert = [UIAlertController
                                 alertControllerWithTitle:nil
                                 message:msg
                                 preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction* yesButton = [UIAlertAction
                                actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                style:UIAlertActionStyleDefault
                                handler:^(UIAlertAction * action) {
        delegate.SelectVideoURL = @"";
        delegate.remove_video = @"";
        delegate.ThumbImageURL = nil;
        delegate.VideoUploadType = @"";
        
                                  /*  if ([delegate.tabPostFrom isEqualToString:@"tab"]){
                                        dispatch_async(dispatch_get_main_queue(), ^{
                                            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
                                            [delegate goToHomePage];
                                        });
                                    }else{
                                        [self.navigationController popToRootViewControllerAnimated:YES];
                                    }*/
                                    [self.navigationController popToRootViewControllerAnimated:YES];

                                }];
    UIAlertAction* noButton = [UIAlertAction
                               actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                               style:UIAlertActionStyleDefault
                               handler:^(UIAlertAction * action) {
                                   //Handle no, thanks button
                               }];
    [alert addAction:yesButton];
    [alert addAction:noButton];
    [self presentViewController:alert animated:YES completion:nil];
    
}


#pragma mark - ICGVideoTrimmerDelegate

- (void)trimmerView:(ICGVideoTrimmerView *)trimmerView didChangeLeftPosition:(CGFloat)startTime rightPosition:(CGFloat)endTime
{
    self.isTrim = true;
    _restartOnPlay = YES;
    [self.player pause];
    self.isPlaying = NO;
    [self stopPlaybackTimeChecker];

    [videoTrimmer hideTracker:true];
    
    //MARK: Changes by arun

    if (startTime != self.startTime) {
        //then it moved the left position, we should rearrange the bar
        [self seekVideoToPos:startTime];
        
//        // Assuming you have a CGFloat value representing time in milliseconds
//        CGFloat timeInMilliseconds = startTime; // Replace this with your actual value
//
//        // Convert milliseconds to seconds
//        double timeInSeconds = (double)timeInMilliseconds / 1000.0;
//
//        // Convert time in seconds to CMTime
//        CMTime cmTime = CMTimeMakeWithSeconds(timeInSeconds, NSEC_PER_SEC);
        
        CMTime time = CMTimeMakeWithSeconds(startTime, self.asset.duration.timescale);
        
//        NSLog(@"startDuration->%f",cmTime);
        
        StartTimeValue = roundf(CMTimeGetSeconds(time));


         NSInteger Endseconds = (NSInteger)StartTimeValue % 60;
         NSInteger Endminutes = ((NSInteger)StartTimeValue / 60) % 60;

         [startTimeLabel setText:[NSString stringWithFormat:@"%02ld:%02ld", (long)Endminutes, (long)Endseconds]];
         
        
    }
    else{ // right has changed
        [self seekVideoToPos:endTime];
        
//        // Assuming you have a CGFloat value representing time in milliseconds
//        CGFloat timeInMilliseconds = endTime; // Replace this with your actual value
//
//        // Convert milliseconds to seconds
//        double timeInSeconds = (double)timeInMilliseconds / 1000.0;
//
//        // Convert time in seconds to CMTime
//        CMTime cmTime = CMTimeMakeWithSeconds(timeInSeconds, NSEC_PER_SEC);
        
        CMTime duration = CMTimeMakeWithSeconds(endTime, self.asset.duration.timescale);
        
        NSLog(@"Durationvalue->%f",duration);
        
    //    //endTime
    //
        EndTimeValue = roundf(CMTimeGetSeconds(duration));
        NSInteger seconds = (NSInteger)EndTimeValue % 60;
        NSInteger minutes = ((NSInteger)EndTimeValue / 60) % 60;
        [EndTimeLabel setText:[NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)seconds]];
        
     
    }
    self.startTime = startTime;
    self.stopTime = endTime;
    
    NSLog(@"StartTime->%f",startTime);
    
    NSLog(@"EndTime->%f",endTime);
        
    
//
//
//    //startTime
//
   

}


#pragma mark - Actions

- (void)deleteTempFile
{
    NSURL *url = [NSURL fileURLWithPath:self.tempVideoPath];
    NSFileManager *fm = [NSFileManager defaultManager];
    BOOL exist = [fm fileExistsAtPath:url.path];
    NSError *err;
    if (exist) {
        [fm removeItemAtURL:url error:&err];
        NSLog(@"file deleted");
        if (err) {
//            NSLog(@"file remove error, %@", err);
        }
    } else {
        NSLog(@"no file by that name");
    }
}

//-(void) trimVideo{
//    [self deleteTempFile];
//
//    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:self.asset];
//    
//    if ([compatiblePresets containsObject:AVAssetExportPresetPassthrough]) {
//
//        self.exportSession = [[AVAssetExportSession alloc]
//                              initWithAsset:self.asset presetName:AVAssetExportPresetPassthrough];
//        // Implementation continues.
//
//        NSURL *furl = [NSURL fileURLWithPath:self.tempVideoPath];
//
//        self.exportSession.outputURL = furl;
//        self.exportSession.outputFileType = AVFileTypeMPEG4;
//
//        CMTime start = CMTimeMakeWithSeconds(self.startTime, self.asset.duration.timescale);
//        CMTime duration = CMTimeMakeWithSeconds(self.stopTime - self.startTime, self.asset.duration.timescale);
//        CMTimeRange range = CMTimeRangeMake(start, duration);
//        self.exportSession.timeRange = range;
//
//        [self.exportSession exportAsynchronouslyWithCompletionHandler:^{
//
//            switch ([self.exportSession status]) {
//                case AVAssetExportSessionStatusFailed:
//
//                    NSLog(@"Export failed: %@", [[self.exportSession error] localizedDescription]);
//                    break;
//                case AVAssetExportSessionStatusCancelled:
//
//                    NSLog(@"Export canceled");
//                    break;
//                default:
//                    NSLog(@"NONE");
//                    dispatch_async(dispatch_get_main_queue(), ^{
//
//                        NSURL *movieUrl = [NSURL fileURLWithPath:self.tempVideoPath];
//                        NSLog(@"MovieURL -->%@",movieUrl);
//                        delegate.VideoTrimStatus = YES;
//                        delegate.SelectVideoURL = self.tempVideoPath;
//                        NSLog(@"MovieURL -->%@",delegate.SelectVideoURL);
////                        UISaveVideoAtPathToSavedPhotosAlbum([movieUrl relativePath], self,@selector(video:didFinishSavingWithError:contextInfo:), nil);
//                        
//                        UIImage *thumbnailImage = [self generateThumbnailImage:movieUrl];
//                        
////                        delegate.selectedImageArray = thumbnailImage;
//                        
////                        [delegate.selectedImageArray addObject:thumbnailImage];
////                        delegate.ThumbImageURL = thumbnailImage ;
//                        
//                        NSLog(@"thumb-->%@",thumbnailImage);
//                        
//              //          [self submitVideoAct];
//                        [self nextPage];
//                        
//                        
//                        
//                        //CheckVideo->
////                        dispatch_async(dispatch_get_main_queue(), ^{
////                                AVPlayerViewController *playerViewController = [AVPlayerViewController new];
////                                AVPlayer *player = [[AVPlayer alloc] initWithURL:[NSURL fileURLWithPath:self.tempVideoPath]];
////                                    playerViewController.player = player;
////                                    [self presentViewController:playerViewController animated:YES completion:^{
////                                                    [player play];
////                                                }];
////                                            });
//                    });
//
//                    break;
//            }
//        }];
//
//    }
//}
-(void) trimVideo{
    [self deleteTempFile];

    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:self.asset];
    
    NSString *preset = AVAssetExportPresetPassthrough;
    
    // Check if passthrough is supported, else fallback to highest quality
    if (![compatiblePresets containsObject:AVAssetExportPresetPassthrough]) {
        preset = AVAssetExportPresetHighestQuality;
    }

    self.exportSession = [[AVAssetExportSession alloc]
                          initWithAsset:self.asset presetName:preset];
    
    NSURL *furl = [NSURL fileURLWithPath:self.tempVideoPath];
    self.exportSession.outputURL = furl;
    self.exportSession.outputFileType = AVFileTypeMPEG4;

    CMTime start = CMTimeMakeWithSeconds(self.startTime, self.asset.duration.timescale);
    CMTime duration = CMTimeMakeWithSeconds(self.stopTime - self.startTime, self.asset.duration.timescale);
    CMTimeRange range = CMTimeRangeMake(start, duration);
    self.exportSession.timeRange = range;

    [self.exportSession exportAsynchronouslyWithCompletionHandler:^{

        switch ([self.exportSession status]) {
            case AVAssetExportSessionStatusFailed:

                NSLog(@"Export failed: %@", [[self.exportSession error] localizedDescription]);
                break;
            case AVAssetExportSessionStatusCancelled:

                NSLog(@"Export canceled");
                break;
            default:
                NSLog(@"NONE");
                dispatch_async(dispatch_get_main_queue(), ^{

                    NSURL *movieUrl = [NSURL fileURLWithPath:self.tempVideoPath];
                    NSLog(@"MovieURL -->%@",movieUrl);
                    delegate.VideoTrimStatus = YES;
                    delegate.SelectVideoURL = self.tempVideoPath;
                    NSLog(@"MovieURL -->%@",delegate.SelectVideoURL);
                    
                    UIImage *thumbnailImage = [self generateThumbnailImage:movieUrl];
                    
                    NSLog(@"thumb-->%@",thumbnailImage);
                    
                    [self nextPage];
                });

                break;
        }
    }];
}

- (void) nextPage{
    //comment by arun
    
//    [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];
    UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    
    //            if (!delegate.editImageFlag)
    //            {
    
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIApplicationDidBecomeActiveNotification
                                                  object:nil];
    dispatch_async(dispatch_get_main_queue(), ^{
        AddProductDetails * addProductObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
        delegate.isformVideo = YES;
        
        // Create an AVURLAsset from the video URL
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL] options:nil];
        
        // Get the duration of the video
        CMTime duration = [asset duration];
        NSTimeInterval seconds = CMTimeGetSeconds(duration);
        //
        //                    NSTimeInterval durationInSeconds = CMTimeGetSeconds(self.player.currentItem.duration);
        NSInteger durationInMilliseconds = (NSInteger)(seconds * 1000);
        delegate.VideoDuration = [NSString stringWithFormat:@"%.0ld", (long)durationInMilliseconds];
        
        NSLog(@"Final Duration-->%@",delegate.VideoDuration);
        NSLog(@"VideoType -->%@",delegate.VideoUploadType);
        
        //        [self.player pause];                                //MARK: QA Fixes
        
        
        if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
            [self.navigationController pushViewController:addProductObj animated:true];
        }else{
            [vc pushViewController:addProductObj animated:YES];
            [addProductObj release];
        }
    });
    //            }
    //            else if(delegate.editImageFlag)
    //            {
    //                [self.navigationController popViewControllerAnimated:NO];
    //            }
    //    coverImageViewController *coverImagePage = [[coverImageViewController alloc]init];
    //    coverImagePage.mediaURL = [NSURL URLWithString:delegate.SelectVideoURL];
    //    [self.navigationController pushViewController:coverImagePage animated:true];
}
- (void) submitVideoAct{
    
    
    
        if (![delegate.SelectVideoURL isEqualToString:@""]){
//            [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];
            UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
    
//            if (!delegate.editImageFlag)
//            {
    
                [[NSNotificationCenter defaultCenter] removeObserver:self
                                                                name:UIApplicationDidBecomeActiveNotification
                                                              object:nil];
                dispatch_async(dispatch_get_main_queue(), ^{
                AddProductDetails * addProductObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
//                    delegate.isformVideo = YES;
                    
                    // Create an AVURLAsset from the video URL
                        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL] options:nil];

                        // Get the duration of the video
                        CMTime duration = [asset duration];
                        NSTimeInterval seconds = CMTimeGetSeconds(duration);
//
//                    NSTimeInterval durationInSeconds = CMTimeGetSeconds(self.player.currentItem.duration);
                    NSInteger durationInMilliseconds = (NSInteger)(seconds * 1000);
                    delegate.VideoDuration = [NSString stringWithFormat:@"%.0ld", (long)durationInMilliseconds];
                    
                    NSLog(@"Final Duration-->%@",delegate.VideoDuration);
                    NSLog(@"VideoType -->%@",delegate.VideoUploadType);
                        
                    [self.player pause];                                //MARK: QA Fixes
                    
                    
                if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
                    [self.navigationController pushViewController:addProductObj animated:true];
                }else{
                    [vc pushViewController:addProductObj animated:YES];
                    [addProductObj release];
                }
                });
//            }
//            else if(delegate.editImageFlag)
//            {
//                [self.navigationController popViewControllerAnimated:NO];
//            }
        }else
        {
            UIAlertController *controller = [UIAlertController alertControllerWithTitle: [delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"Please Select images to continue"] preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
            }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }
}

//- (IBAction)trimVideo:(id)sender
//{
//    [self deleteTempFile];
//
//    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:self.asset];
//    if ([compatiblePresets containsObject:AVAssetExportPresetMediumQuality]) {
//
//        self.exportSession = [[AVAssetExportSession alloc]
//                              initWithAsset:self.asset presetName:AVAssetExportPresetPassthrough];
//        // Implementation continues.
//
//        NSURL *furl = [NSURL fileURLWithPath:self.tempVideoPath];
//
//        self.exportSession.outputURL = furl;
//        self.exportSession.outputFileType = AVFileTypeQuickTimeMovie;
//
//        CMTime start = CMTimeMakeWithSeconds(self.startTime, self.asset.duration.timescale);
//        CMTime duration = CMTimeMakeWithSeconds(self.stopTime - self.startTime, self.asset.duration.timescale);
//        CMTimeRange range = CMTimeRangeMake(start, duration);
//        self.exportSession.timeRange = range;
//
//        [self.exportSession exportAsynchronouslyWithCompletionHandler:^{
//
//            switch ([self.exportSession status]) {
//                case AVAssetExportSessionStatusFailed:
//
//                    NSLog(@"Export failed: %@", [[self.exportSession error] localizedDescription]);
//                    break;
//                case AVAssetExportSessionStatusCancelled:
//
//                    NSLog(@"Export canceled");
//                    break;
//                default:
//                    NSLog(@"NONE");
//                    dispatch_async(dispatch_get_main_queue(), ^{
//
//                        NSURL *movieUrl = [NSURL fileURLWithPath:self.tempVideoPath];
//                        UISaveVideoAtPathToSavedPhotosAlbum([movieUrl relativePath], self,@selector(video:didFinishSavingWithError:contextInfo:), nil);
//                    });
//
//                    break;
//            }
//        }];
//
//    }
//}

- (void)video:(NSString*)videoPath didFinishSavingWithError:(NSError*)error contextInfo:(void*)contextInfo {
    if (error) {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Error" message:@"Video Saving Failed"
                                                       delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
        [alert show];
    } else {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Video Saved" message:@"Saved To Photo Album"
                                                       delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
        [alert show];
    }
}

- (void)viewDidLayoutSubviews
{
//    self.playerLayer.frame = CGRectMake(0, 0, self.videoLayer.frame.size.width, self.videoLayer.frame.size.height);
}

- (void)tapOnVideoLayer:(UITapGestureRecognizer *)tap
{
    if (self.isPlaying) {
        [self.player pause];
        [self stopPlaybackTimeChecker];
//        [PlayImg setHidden:NO];
    }else {
        if (_restartOnPlay){
            [self seekVideoToPos: self.startTime];
            [videoTrimmer seekToTime:self.startTime];
            _restartOnPlay = NO;
        }
        [self.player play];
//        [PlayImg setHidden:YES];
        [self startPlaybackTimeChecker];
    }
    self.isPlaying = !self.isPlaying;
    [PlayImg setHidden:self.isPlaying];
    NSLog(@"self.playerItem.status1 %ld",(long)self.player.status);
    [videoTrimmer hideTracker:!self.isPlaying];
}

- (void)startPlaybackTimeChecker
{
    [self stopPlaybackTimeChecker];
    
    self.playbackTimeCheckerTimer = [NSTimer scheduledTimerWithTimeInterval:0.1f target:self selector:@selector(onPlaybackTimeCheckerTimer) userInfo:nil repeats:YES];
}

- (void)stopPlaybackTimeChecker
{
    if (self.playbackTimeCheckerTimer) {
        [self.playbackTimeCheckerTimer invalidate];
        self.playbackTimeCheckerTimer = nil;
    }
}

#pragma mark - PlaybackTimeCheckerTimer

- (void)onPlaybackTimeCheckerTimer
{
    CMTime curTime = [self.player currentTime];
    Float64 seconds = CMTimeGetSeconds(curTime);
    if (seconds < 0){
        seconds = 0; // this happens! dont know why.
    }
    self.videoPlaybackPosition = seconds;

    [videoTrimmer seekToTime:seconds];
    
    if (self.videoPlaybackPosition >= self.stopTime) {
        self.videoPlaybackPosition = self.startTime;
        [self seekVideoToPos: self.startTime];
        [videoTrimmer seekToTime:self.startTime];
    }
}

- (void)seekVideoToPos:(CGFloat)pos
{
    self.videoPlaybackPosition = pos;
    CMTime time = CMTimeMakeWithSeconds(self.videoPlaybackPosition, self.player.currentTime.timescale);

    NSLog(@"seekVideoToPos time:%.2f", CMTimeGetSeconds(time));
    [self.player seekToTime:time toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero];
}


- (void)dealloc {
    [videoTrimmer release];
    [super dealloc];
}

# pragma  mark - VideoThumb

- (UIImage *)generateThumbnailImage:(NSURL *)videoURL {
    AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:videoURL options:nil];
    AVAssetImageGenerator *imageGenerator = [[AVAssetImageGenerator alloc] initWithAsset:asset];

    // Set the time for which you want to generate the thumbnail (e.g., at time 0)
    CMTime time = CMTimeMakeWithSeconds(0.0, 1);
    NSError *error = nil;
    CGImageRef imageRef = [imageGenerator copyCGImageAtTime:time actualTime:NULL error:&error];

    if (error) {
        NSLog(@"Error generating thumbnail: %@", error.localizedDescription);
        return nil;
    }

    UIImage *thumbnail = [UIImage imageWithCGImage:imageRef];
    CGImageRelease(imageRef);

    return thumbnail;
}

@end
