//
//  coverImageViewController.m
//  HSJoysale
//
//  Created by MAC pro 2.9Ghz on 04/01/24.
//  Copyright © 2024 Hitasoft. All rights reserved.
//

//#import "coverImageViewController.h"
//
//@interface coverImageViewController ()
//
//@end
//
//@implementation coverImageViewController
//
//- (void)viewDidLoad {
//    [super viewDidLoad];
//    // Do any additional setup after loading the view from its nib.
//}
//
///*
//#pragma mark - Navigation
//
//// In a storyboard-based application, you will often want to do a little preparation before navigation
//- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
//    // Get the new view controller using [segue destinationViewController].
//    // Pass the selected object to the new view controller.
//}
//*/
//
//@end
/*
 
 The MIT License (MIT)
 
 Copyright (c) 2018 INTUZ
 
 Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
 
 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
 
 */


#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import "coverImageViewController.h"
#import "AddProductDetails.h"
#import "VideoRecordPage.h"

@interface coverImageViewController ()

@property (strong, nonatomic) NSURL *trimmedVideoUrl;
@property (strong, nonatomic) AVAsset *asset;
@property (strong, nonatomic) AVAsset *assetTrimmed;
@property (strong, nonatomic) AVAssetExportSession *exportSession;

@property (assign, nonatomic) BOOL isPushVideoTrim;

@end

@implementation coverImageViewController

@synthesize trimmedVideoUrl;
/*
// To Present Video Trimer View Controller
+ (void) presentVideoTrimController:(UIViewController *)controller mediaURL:(NSURL *)mediaURL completion:(CompleteVideoEditing)complete {
    INTVideoTrimViewController *videoTrimController = [[INTVideoTrimViewController alloc] initWithNibName:@"INTVideoTrimViewController" bundle:nil];
    videoTrimController.mediaURL=mediaURL;
    videoTrimController.completionBlock=complete;
    videoTrimController.isPushVideoTrim = false;
    videoTrimController.view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.3];
    [controller presentViewController:videoTrimController animated:true completion:nil];
}

// To Push Video Trimer View Controller
+ (void) pushVideoTrimController:(UIViewController *)controller mediaURL:(NSURL *)mediaURL completion:(CompleteVideoEditing)complete {
    INTVideoTrimViewController *videoTrimController = [[INTVideoTrimViewController alloc] initWithNibName:@"INTVideoTrimViewController" bundle:nil];
    videoTrimController.mediaURL=mediaURL;
    videoTrimController.completionBlock=complete;
    videoTrimController.isPushVideoTrim = true;
    videoTrimController.view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:.3];
    [controller.navigationController pushViewController:videoTrimController animated:true];
}
*/
- (void)viewDidLoad {
    [super viewDidLoad];
    [self setUpSlider];
    sec = 0.0;
    // Set Video Fill Mode & Configurations.
    [viewVideo setVideoFillMode:AVLayerVideoGravityResizeAspect];
    [viewVideo setDelegate:self];
    [viewVideo setIsLooping:FALSE];
    [viewVideo enableTimeUpdates];
    coverImage.hidden = true;
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    NSString *filePath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"selectedVideo.mp4"];
    self.asset = [AVAsset assetWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
    

    if(_mediaURL)
    {
        [self convertVideoToMP4:_mediaURL withFilePath:filePath completion:^(BOOL success) {

            // Configure Video Trimer Object.
     //       self.asset = [AVAsset assetWithURL:[NSURL fileURLWithPath:filePath]];
            NSLog(@"duration %f", CMTimeGetSeconds(self.asset.duration));

            CGFloat assetDuration = CMTimeGetSeconds(self.asset.duration);
            [videoTrimmer setAssetValue:self.asset];
            [videoTrimmer setThemeColor:[UIColor clearColor]];
            [videoTrimmer setMinLength:3];
            CGFloat maxVideoLength = 60;
            [videoTrimmer setMaxLength:assetDuration < maxVideoLength ? assetDuration : maxVideoLength];
            [videoTrimmer setBorderWidth:5];
            [videoTrimmer setThemeColor:[UIColor clearColor]];
            [videoTrimmer hideTracker:TRUE];
            [videoTrimmer setDelegate:self];
            [videoTrimmer setLeftThumbImage:[UIImage imageNamed:@"video_slider_image"]];
            [videoTrimmer setRightThumbImage:[UIImage imageNamed:@"video_slider_image"]];
            // important: reset subviews
            [videoTrimmer resetSubviews];
            [videoTrimmer setHidden:TRUE];
            
            
            [viewcoverOptions setAssetValue:self.asset];
            [viewcoverOptions setThemeColor:[UIColor clearColor]];
            [viewcoverOptions setMinLength:3];
            [viewcoverOptions setMaxLength:assetDuration < maxVideoLength ? assetDuration : maxVideoLength];
            [viewcoverOptions setBorderWidth:5];
            [viewcoverOptions setThemeColor:[UIColor clearColor]];
            [viewcoverOptions hideTracker:TRUE];
            [viewcoverOptions setDelegate:self];
            [viewcoverOptions setLeftThumbImage:[UIImage imageNamed:@"video_slider_image"]];
            [viewcoverOptions setRightThumbImage:[UIImage imageNamed:@"video_slider_image"]];
            [viewcoverOptions resetSubviews];
            [viewcoverOptions setHidden:FALSE];
            [_BackBtn setTitle:[delegate.languageDict objectForKey:@"back"] forState:UIControlStateNormal];
               [_BackBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
               [_BackBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
            [_NextBtn setTitle:[delegate.languageDict objectForKey:@"next"] forState:UIControlStateNormal];
               [_NextBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
               [_NextBtn.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
//            [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateNormal];
//            [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateHighlighted];
            UIView *thumbView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 50, 80)];
            thumbView.backgroundColor = [UIColor clearColor]; // Set the background color of the thumb view

            // Add border to the white box
            UIView *whiteBox = [[UIView alloc] initWithFrame:CGRectMake(10, 17, 30, 45)]; // Adjust the frame as needed
            whiteBox.backgroundColor = [UIColor clearColor]; // Set the background color of the white box
            whiteBox.layer.borderWidth = 2.0; // Set the border width
            whiteBox.layer.borderColor = [UIColor whiteColor].CGColor; // Set the border color
            whiteBox.layer.cornerRadius = 5.0;
            
            UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 60, 50, 20)]; // Adjust the frame as needed
            label.text = [delegate.languageDict objectForKey:@"cover"]; // Set the text for the label
            label.textAlignment = NSTextAlignmentCenter; // Center-align the text
            label.textColor = [UIColor whiteColor]; // Set the text color
            label.font = [UIFont systemFontOfSize:10.0];
            
            [thumbView addSubview:whiteBox];
            [thumbView addSubview:label];
            viewcoverOptions.leftThumbImage = [UIImage imageNamed:@"mapBgImage"];
            viewcoverOptions.rightThumbImage = [UIImage imageNamed:@"mapBgImage"];
            viewcoverOptions.trackerColor = clearcolor;
            [sliderTime setThumbImage:[self imageFromView:thumbView] forState:UIControlStateNormal];
            [sliderTime setThumbImage:[self imageFromView:thumbView] forState:UIControlStateHighlighted];
            [self setupVideoWithAsset:self.asset];
        }];
    }
    
}
- (UIImage *)imageFromView:(UIView *)view {
    UIGraphicsBeginImageContextWithOptions(view.bounds.size, NO, 0.0);
    [view.layer renderInContext:UIGraphicsGetCurrentContext()];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self pauseVideo];
}
//MARK: changes by arun
- (void)viewWillAppear:(BOOL)animated{
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Button Methods

// Perform cancel action to remove Video Trimer View.
- (IBAction)btnCancelTapped:(id)sender {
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

// Perform upload action to trim the Video and provide file path.
- (IBAction)btnUploadTapped:(id)sender {
    // Trim Video for Selected Range.
    NSString *filePath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"selectedVideo.mp4"];

//    AVURLAsset *asset=  [AVAsset assetWithURL:[NSURL fileURLWithPath:filePath]];
//    AVURLAsset *asset=[[AVURLAsset alloc] initWithURL:self.trimmedVideoUrl options:nil];
    AVURLAsset *asset = [AVAsset assetWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
    AVAssetImageGenerator *generator = [[AVAssetImageGenerator alloc] initWithAsset:asset];
    generator.appliesPreferredTrackTransform=TRUE;

    CGFloat videoLenght=((float)asset.duration.value)/((float)asset.duration.timescale);
    NSLog(@"asset.duration.value:%f", ((float)asset.duration.value));
    NSLog(@"asset.duration.timescale:%f", ((float)asset.duration.timescale));
    CMTime thumbTime = CMTimeMakeWithSeconds(sec,videoLenght);

    AVAssetImageGeneratorCompletionHandler handler = ^(CMTime requestedTime, CGImageRef im, CMTime actualTime, AVAssetImageGeneratorResult result, NSError *error){
        if (result != AVAssetImageGeneratorSucceeded) {
            NSLog(@"couldn't generate thumbnail, error:%@", error);
        }else{
            cover_img = [UIImage imageWithCGImage:im];
            UIImage *thumbnailImage = cover_img;
            delegate.ThumbImageURL = thumbnailImage;
            NSLog(@"thumb-->%@",thumbnailImage);
            dispatch_async(dispatch_get_main_queue(), ^{
            [self submitVideoAct];
            });
            /*
            dispatch_async(dispatch_get_main_queue(), ^{
                coverImage.image = cover_img;
             //   [coverImage setImage:cover_img];
                coverImage.hidden = false;
            });
            */
//            UIImage *image=[self.class scaledImage:[UIImage imageWithCGImage:im]];
//            [self performSelectorOnMainThread:@selector(setVideoImage:) withObject:image  waitUntilDone:NO];
        }
    };

    [generator generateCGImagesAsynchronouslyForTimes:[NSArray arrayWithObject:[NSValue valueWithCMTime:thumbTime]] completionHandler:handler];
    
}

- (void) submitVideoAct{
    
    
    
        if (![delegate.SelectVideoURL isEqualToString:@""]){
            VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
            [self.navigationController pushViewController:videorecordObj animated:true];
            /*
//            [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];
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
            */
        }else
        {
            UIAlertController *controller = [UIAlertController alertControllerWithTitle: [delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"Please Select images to continue"] preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
            }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }
}
    
    - (IBAction)btnUploadTapped1:(id)sender {

    [self trimVideoWithCompletion:^{
        
        // Call Completion Block.
        if (self.completionBlock) {
            if(self.trimmedVideoUrl) {
                self.completionBlock(true, self.trimmedVideoUrl);
            }
            else {
                self.completionBlock(false, nil);
            }
        }
        
        [self dismissVideoTrim];
    }];
}

// Perform play/pause action for video.
- (IBAction)btnPlayPauseTapped:(id)sender {
    
    if (viewVideo.isPlaying) {
        [self pauseVideo];
    }
    else {
        [self playVideo];
    }
}

#pragma mark - SetUp Slider

// Setip slider Video.
- (void)setUpSlider {
    
    [sliderTime addTarget:self action:@selector(scrubbingDidStart) forControlEvents:UIControlEventTouchDown];
    [sliderTime addTarget:self action:@selector(scrubbingDidChange) forControlEvents:UIControlEventValueChanged];
    [sliderTime addTarget:self action:@selector(scrubbingDidEnd) forControlEvents:UIControlEventTouchUpInside];
    [sliderTime addTarget:self action:@selector(scrubbingDidEnd) forControlEvents:UIControlEventTouchUpOutside];
    
}

// Video player slider did start dragging.
- (void)scrubbingDidStart {
    [viewVideo startScrubbing];
//    [sliderTime setThumbImage:[UIImage imageNamed:@"play_seek_icon"] forState:UIControlStateNormal];
//    [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateNormal];
//    [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateHighlighted];
}

// Video player slider did change value by dragging.
- (void)scrubbingDidChange {
    
    videoPlaybackTime = sliderTime.value;
    NSLog(@"PLAYBACKTIME: %f",[self getCurrentPlaybackTime]);
    [viewVideo scrub:[self getCurrentPlaybackTime]];
    isScrubbing = TRUE;
    [self updateTimeLabel];
}


// Video player slider did end draging.
- (void)scrubbingDidEnd {
//    [sliderTime setThumbImage:[UIImage imageNamed:@"play_seek_active_icon"] forState:UIControlStateNormal];
//    [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateNormal];
//    [sliderTime setThumbImage:[UIImage imageNamed:@"StarFull"] forState:UIControlStateHighlighted];
    [viewVideo stopScrubbing];
    isScrubbing = FALSE;
    [self updateTimeLabel];
}

#pragma mark - Other Methods

// Perform close video trimer view action.
- (void) dismissVideoTrim {
    if (self.isPushVideoTrim == true) {
        [self.navigationController popViewControllerAnimated:true];
    }
    else {
        [self dismissViewControllerAnimated:true completion:nil];
    }
}

// Setup video with AVAsset object.
- (void)setupVideoWithAsset:(AVAsset *)asset {
    
    videoDuration = roundf(CMTimeGetSeconds(asset.duration));
    [viewVideo reset];
    
    NSInteger seconds = (NSInteger)videoDuration % 60;
    NSInteger minutes = ((NSInteger)videoDuration / 60) % 60;
    
    [lblTime setText:[NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)seconds]];
    
    [viewVideo disableAirplay];
    [viewVideo setVideoFillMode:AVLayerVideoGravityResizeAspectFill];
    [viewVideo setDelegate:self];
    
    [viewVideo setAsset:asset];
}

// Perform Play Video.
- (void)playVideo {
    
    [viewVideo play];
    [btnPlayPause setSelected:TRUE];
}

// Perform pause Video.
- (void)pauseVideo {
    
    [viewVideo pause];
    [btnPlayPause setSelected:FALSE];
}

// Update video time label.
- (void)updateTimeLabel {
    NSString *strCurrentTime = [self timeFormatted:[self getCurrentPlaybackTime]];
    sec = [self getCurrentPlaybackTime];
    [lblTime setText:strCurrentTime];
    
}

// Update video time label.
- (CGFloat)getCurrentPlaybackTime {
    
    return videoPlaybackTime - videoTrimStartTime;
}

// Get Trimed video duration.
- (CGFloat)getVideoDuration {
    
    return videoTrimEndTime - videoTrimStartTime;
}

// Get Formatted time to display.
- (NSString *)timeFormatted:(NSInteger)totalSeconds {
    NSInteger seconds = totalSeconds % 60;
    NSInteger minutes = (totalSeconds / 60) % 60;
    return [NSString stringWithFormat:@"%02ld:%02ld",(long)minutes, (long)seconds];
}

// Perform Triming on Selected Range.
- (void)trimVideoWithCompletion:(void(^)(void))completion {
    
    if(!trimmedVideoUrl) {
        trimmedVideoUrl = [NSURL fileURLWithPath:[[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) lastObject] stringByAppendingPathComponent:@"video.mp4"]];
    }
    
    NSLog(@"%@",trimmedVideoUrl);
    if([[NSFileManager defaultManager] fileExistsAtPath:trimmedVideoUrl.path]) {
        [[NSFileManager defaultManager] removeItemAtURL:trimmedVideoUrl error:nil];
    }
    
    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:self.asset];
    if ([compatiblePresets containsObject:AVAssetExportPresetHighestQuality]) {
        self.exportSession = [[AVAssetExportSession alloc] initWithAsset:self.asset presetName:AVAssetExportPresetPassthrough];
        self.exportSession.outputURL = trimmedVideoUrl;
        self.exportSession.outputFileType = AVFileTypeMPEG4;
        
        CMTime start = CMTimeMakeWithSeconds(videoTrimStartTime, self.asset.duration.timescale);
        CMTime duration = CMTimeMakeWithSeconds([self getVideoDuration], self.asset.duration.timescale);
        CMTimeRange range = CMTimeRangeMake(start, duration);
        self.exportSession.timeRange = range;
        
        [self.exportSession exportAsynchronouslyWithCompletionHandler:^{
            switch ([self.exportSession status]) {
                case AVAssetExportSessionStatusFailed:
                    NSLog(@"Export failed: %@", [[self.exportSession error] localizedDescription]);
                    break;
                case AVAssetExportSessionStatusCancelled:
                    NSLog(@"Export cancelled");
                    break;
                case AVAssetExportSessionStatusCompleted: {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if(completion) {
                            completion();
                        }
                    });
                    break;
                }
                default:
                    NSLog(@"NONE");
                    break;
            }
        }];
        
    }
}


// Convert Trimed Video on MP4 formate.
- (void)convertVideoToMP4:(NSURL *)selectedVideoUrl withFilePath:(NSString *)filePath completion:(void(^)(BOOL success))completion {
    if([[NSFileManager defaultManager] fileExistsAtPath:filePath]) {
        [[NSFileManager defaultManager] removeItemAtPath:filePath error:nil];
    }
    NSURL *videoFullUrl = [NSURL fileURLWithPath:filePath];
    
    AVAsset *asset = [[AVURLAsset alloc] initWithURL:selectedVideoUrl options:nil];
    if([[selectedVideoUrl.lastPathComponent lowercaseString] containsString:[@".mp4" lowercaseString]]) {
        NSData *videoData = [NSData dataWithContentsOfURL:selectedVideoUrl];
        [videoData writeToFile:videoFullUrl.absoluteString atomically:NO];
        if (completion) {
            completion(TRUE);
        }
    }

    NSArray *compatiblePresets = [AVAssetExportSession exportPresetsCompatibleWithAsset:asset];
    if ([compatiblePresets containsObject:AVAssetExportPresetLowQuality]) {
        __block UIBackgroundTaskIdentifier bgTask = [[UIApplication sharedApplication] beginBackgroundTaskWithName:@"bgTask" expirationHandler:^{
            [[UIApplication sharedApplication] endBackgroundTask:bgTask];
            bgTask = UIBackgroundTaskInvalid;
        }];
        _exportSession = [[AVAssetExportSession alloc]initWithAsset:asset presetName:AVAssetExportPresetHighestQuality];
        
        _exportSession.shouldOptimizeForNetworkUse = YES;
        _exportSession.outputURL = videoFullUrl;
        _exportSession.outputFileType = AVFileTypeMPEG4;
        
        [_exportSession exportAsynchronouslyWithCompletionHandler:^{
            /*
             AVAssetExportSessionStatusUnknown,
             AVAssetExportSessionStatusWaiting,
             AVAssetExportSessionStatusExporting,
             */
            dispatch_async(dispatch_get_main_queue(), ^{
                switch ([_exportSession status]) {
                    case AVAssetExportSessionStatusFailed:
                    case AVAssetExportSessionStatusCancelled: {
                        if (completion) {
                            completion(FALSE);
                        }
                        _exportSession = nil;
                    }
                        break;
                    case AVAssetExportSessionStatusCompleted:{
                        if (completion) {
                            completion(TRUE);
                        }
                        _exportSession = nil;
                        break;
                    }
                    default:
                        break;
                }
                [[UIApplication sharedApplication] endBackgroundTask:bgTask];
                bgTask = UIBackgroundTaskInvalid;
            });
        }];
    }
}

#pragma mark - ICGVideoTrimmerDelegate

- (void)trimmerView:(ICGVideoTrimmerView *)trimmerView didChangeLeftPosition:(CGFloat)startTime rightPosition:(CGFloat)endTime {

    if(startTime >= 0) {
        videoTrimStartTime = startTime;
        videoTrimEndTime = endTime;
        [sliderTime setMinimumValue:videoTrimStartTime];
        [sliderTime setMaximumValue:videoTrimEndTime];
        [sliderTime setValue:videoTrimStartTime];
        videoPlaybackTime = videoTrimStartTime;
        [lblTrimmedTime setText:[NSString stringWithFormat:@"%.2f - %.2f",videoTrimStartTime,videoTrimEndTime]];
        
        [viewVideo seekToTime:videoTrimStartTime completion:^{
            [self pauseVideo];
        }];
    }
}

#pragma mark - INTVideoPlayer Delegate

// Video Player delegate and called when video is ready to play.
- (void)videoPlayerIsReadyToPlayVideo:(INTVideoPlayerView *)videoPlayer {
    
    videoDuration = CMTimeGetSeconds(videoPlayer.player.currentItem.duration);
    [sliderTime setValue:videoTrimStartTime animated:TRUE];
    [self updateTimeLabel];
    [viewVideo seekToTime:videoTrimStartTime completion:^{
        [self pauseVideo];
    }];
}

// Video Player delegate and called when video is reached to end of file.
- (void)videoPlayerDidReachEnd:(INTVideoPlayerView *)videoPlayer {
}

// Video Player delegate and called when playback time is changed.
- (void)videoPlayer:(INTVideoPlayerView *)videoPlayer timeDidChange:(CMTime)cmTime {
    if(isScrubbing) {
        return;
    }
    videoDuration = CMTimeGetSeconds(videoPlayer.player.currentItem.duration);
    CGFloat time = CMTimeGetSeconds(cmTime);
    if(floorf(time) >= videoTrimEndTime && viewVideo.isPlaying) {
        videoPlaybackTime = videoTrimStartTime;
        [sliderTime setValue:videoPlaybackTime animated:TRUE];
        [self pauseVideo];
        [viewVideo seekToTime:videoTrimStartTime completion:^{
        }];
    }
    else {
        videoPlaybackTime = ceilf(time);
    }

    [sliderTime setValue:videoPlaybackTime animated:TRUE];
    [self updateTimeLabel];

}

// Video Player delegate and called when getting error while playing video.
- (void)videoPlayer:(INTVideoPlayerView *)videoPlayer didFailWithError:(NSError *)error {
    NSLog(@"Error : %@", [error localizedDescription]);
}


- (void)dealloc {
    [_BackBtn release];
    [_NextBtn release];
    [super dealloc];
}
@end
