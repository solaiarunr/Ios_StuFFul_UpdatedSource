//
//  VideoRecordingPage.m
//  HSJoysale
//
//  Created by HTS-Installation on 21/12/23.
//  Copyright © 2023 Hitasoft. All rights reserved.
//

#import "VideoRecordingPage.h"
#import "VideoRecordingManager.h"
#import "VideoRecordingWriter.h"
#import "VideoRecordingProgress.h"
#import "coverImageViewController.h"
#import <AVKit/AVKit.h>

#import "VideoRecordPage.h"

@interface VideoRecordingPage () <VideoRecordingManagerDelegate>

@property (nonatomic, strong) VideoRecordingManager *recordingManager;

@property (nonatomic, weak) VideoRecordingProgress *recordingProgress;



@end

@implementation VideoRecordingPage

- (VideoRecordingManager *)recordingManager {
    if (!_recordingManager) {
        _recordingManager = [[VideoRecordingManager alloc] init];
//        _recordingManager.maxRecordingTime = 60.0;
        _recordingManager.maxRecordingTime = [delegate.video_max_size floatValue];
        _recordingManager.delegate = self;
    }
    return _recordingManager;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    // Do any additional setup after loading the view.
    
    self.recordingManager.previewLayer.frame = self.view.bounds;
    [self.view.layer insertSublayer:self.recordingManager.previewLayer atIndex:0];
    [self.recordingManager startCapture];
    
    if (delegate.FrontCamera){
        [self.recordingManager switchCameraInputDeviceToFront];
    }else{
        if (delegate.flashmode){
            [self.recordingManager openFlashLight];
        }
    }
    
//    dispatch_async(dispatch_get_main_queue(), ^{
//        [self.recordingManager startRecoring];
//
//    });
   
    [self configUI];
    
    
    
  
}
//MARK: changes by arun
- (void)viewWillAppear:(BOOL)animated{
    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
    }
}
- (void)viewDidDisappear:(BOOL)animated{
    if (delegate.flashmode){
        [self.recordingManager closeFlashLight];
        delegate.flashmode = NO;
    }
 
}

- (void)configUI {
    
    self.recordingProgress = [[VideoRecordingProgress alloc]init];
    [self.recordingProgress setFrame:CGRectMake(30, (self.view.frame.size.height - 120), (delegate.windowWidth - 60), 3)];
    // Convert hexadecimal color code to RGB values
    CGFloat red = 29.0 / 255.0;
    CGFloat green = 191.0 / 255.0;
    CGFloat blue = 115.0 / 255.0;
    // Create UIColor with the RGB values
    UIColor *color = [UIColor colorWithRed:red green:green blue:blue alpha:1.0];
    self.recordingProgress.progressTintColor = color;
    self.recordingProgress.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.recordingProgress];
    
    
    
    
    nextButton = [[UIButton alloc]init];
    [nextButton setFrame:CGRectMake(delegate.windowWidth-100,delegate.windowHeight-75,95,50)];
    [nextButton setTitle:[delegate.languageDict objectForKey:@"next"] forState:UIControlStateNormal];
    [nextButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [nextButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [nextButton addTarget:self action:@selector(nextButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [nextButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
//    [self.view addSubview:nextButton];        MARK: Next Button Hidden line
//    nextButton.isUserInteractionEnabled = NO;
//    [nextButton setUserInteractionEnabled:NO];
    [nextButton setEnabled:NO];
    [nextButton setHidden:YES];
    
    
    BackButton = [[UIButton alloc]init];
    [BackButton setFrame:CGRectMake(5,delegate.windowHeight-75,100,50)];
    [BackButton setTitle:[delegate.languageDict objectForKey:@"back"] forState:UIControlStateNormal];
    [BackButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [BackButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [BackButton addTarget:self action:@selector(backbtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:BackButton];
    
    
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
    
    
    if (is_iPhoneX) {
        camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/2-40, delegate.windowHeight-105,80,80)];
    }else{
        camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/  2-40, delegate.windowHeight-95,80,80)];
    }
    [camerabutton setImage:[UIImage imageNamed:@"Pause_@2x"] forState:UIControlStateNormal];
//    [camerabutton setImage:[UIImage imageNamed:@"stopvideo"] forState:UIControlStateNormal];
    
    [camerabutton setTintColor:[UIColor blueColor]];
    [camerabutton.layer setCornerRadius:20.0];
    
    [camerabutton addTarget:self action:@selector(stopRecording:) forControlEvents:UIControlEventTouchUpInside];
//    [camerabutton setUserInteractionEnabled:NO];
    [camerabutton setEnabled:NO];
    
    
    [self.view addSubview:camerabutton];
    
    double delayInSeconds = 2.0;
    // Convert the time delay to a dispatch time
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInSeconds * NSEC_PER_SEC));

    // Get the main queue (or any other queue where you want the code to be executed)
    dispatch_queue_t myQueue = dispatch_get_main_queue();

    // Perform a delayed dispatch
    dispatch_after(popTime, myQueue, ^{
        // Code to be executed after the delay
        NSLog(@"Delayed execution after %f seconds", delayInSeconds);
        
        [self.recordingManager startRecoring];

        // Your code here...
    });
    
}


- (IBAction)stopRecording:(id)sender {
    
    [self.recordingManager stopRecordingHandler:^(UIImage *firstFrameImage) {
        NSLog(@"firstIMg-->%@",firstFrameImage);
        NSLog(@"VideoURL-->%@",self.recordingManager.videoPath);
        
        //        delegate.SelectVideoURL = [NSURL fileURLWithPath:self.recordingManager.videoPath];
        delegate.SelectVideoURL = self.recordingManager.videoPath;
        
        dispatch_async(dispatch_get_main_queue(), ^{
//            VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
//            [self.navigationController pushViewController:videorecordObj animated:true];
            coverImageViewController *coverImagePage = [[coverImageViewController alloc]init];
            coverImagePage.mediaURL = [NSURL URLWithString:delegate.SelectVideoURL];
            [self.navigationController pushViewController:coverImagePage animated:true];
        });
        
        //        [_playVideoBtn setImage:firstFrameImage forState:UIControlStateNormal];
    }];
}


-(IBAction)nextButtonTapped:(id)sender{
    [self.recordingManager stopRecordingHandler:^(UIImage *firstFrameImage) {
        NSLog(@"firstIMg-->%@",firstFrameImage);
        NSLog(@"VideoURL-->%@",self.recordingManager.videoPath);
        
        //        delegate.SelectVideoURL = [NSURL fileURLWithPath:self.recordingManager.videoPath];
        delegate.SelectVideoURL = self.recordingManager.videoPath;
        
        dispatch_async(dispatch_get_main_queue(), ^{
//            VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
//            [self.navigationController pushViewController:videorecordObj animated:true];
            coverImageViewController *coverImagePage = [[coverImageViewController alloc]init];
            coverImagePage.mediaURL = [NSURL URLWithString:delegate.SelectVideoURL];
            [self.navigationController pushViewController:coverImagePage animated:true];
        });
        
//        dispatch_async(dispatch_get_main_queue(), ^{
//            VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
//            [self.navigationController pushViewController:videorecordObj animated:true];
//        });
        
        //        [_playVideoBtn setImage:firstFrameImage forState:UIControlStateNormal];
    }];
}


-(IBAction)backbtn:(id)sender{
//    [self.navigationController popViewControllerAnimated:NO];
    NSString * msg;
    
    msg = [delegate.languageDict objectForKey:@"stop_record"];
  
    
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
        [self.recordingManager stopRecoring];
        
                                  /*  if ([delegate.tabPostFrom isEqualToString:@"tab"]){
                                        dispatch_async(dispatch_get_main_queue(), ^{
                                            [self performSelectorOnMainThread:@selector(startLoading) withObject:nil waitUntilDone:YES];
                                            [delegate goToHomePage];
                                        });
                                    }else{
                                        [self.navigationController popToRootViewControllerAnimated:YES];
                                    }*/
//                                    [self.navigationController popToRootViewControllerAnimated:YES];
        [self.navigationController popViewControllerAnimated:NO];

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
//    [self.navigationController popViewControllerAnimated:NO];
    NSString * msg;
    
    msg = [delegate.languageDict objectForKey:@"stop_record"];
  
    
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
        [self.recordingManager stopRecoring];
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

#pragma mark - SRRecordingManagerDelegate

- (void)updateRecordingProgress:(CGFloat)progress {
    _recordingProgress.progress = progress;
    NSLog(@"progress-->%f",progress);
    NSLog(@"duration-->%f",[delegate.video_max_duration floatValue]);
    NSLog(@"max-->%f",[delegate.video_max_size floatValue]);
    
    if (progress >= [delegate.video_max_duration floatValue]) {
//        [self stopRecording];
        [self.recordingManager stopRecordingHandler:^(UIImage *firstFrameImage) {
            NSLog(@"firstIMg-->%@",firstFrameImage);
            NSLog(@"VideoURL-->%@",self.recordingManager.videoPath);
            
            delegate.SelectVideoURL = self.recordingManager.videoPath;
            
//            dispatch_async(dispatch_get_main_queue(), ^{
//                AVPlayerViewController *playerViewController = [AVPlayerViewController new];
//                AVPlayer *player = [[AVPlayer alloc] initWithURL:[NSURL fileURLWithPath:delegate.SelectVideoURL]];
//                playerViewController.player = player;
//                [self presentViewController:playerViewController animated:YES completion:^{
//                    [player pause];
//                }];
//            });
            dispatch_async(dispatch_get_main_queue(), ^{
    //            VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
    //            [self.navigationController pushViewController:videorecordObj animated:true];
                coverImageViewController *coverImagePage = [[coverImageViewController alloc]init];
                coverImagePage.mediaURL = [NSURL URLWithString:delegate.SelectVideoURL];
                [self.navigationController pushViewController:coverImagePage animated:true];
            });
            
//            dispatch_async(dispatch_get_main_queue(), ^{
//                VideoRecordPage *videorecordObj = [[VideoRecordPage alloc]init];
//                [self.navigationController pushViewController:videorecordObj animated:true];
//            });
    //        [_playVideoBtn setImage:firstFrameImage forState:UIControlStateNormal];
        }];
    }
    
    if (progress >= 0.03){
//        [camerabutton setUserInteractionEnabled:YES];
//        [nextButton setUserInteractionEnabled:YES];
        [nextButton setEnabled:YES];
        [nextButton setHidden:NO];
        [camerabutton setEnabled:YES];
    }
    
}



@end
