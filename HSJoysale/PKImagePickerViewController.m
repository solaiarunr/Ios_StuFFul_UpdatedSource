//
//  MyImagePickerViewController.m
//  cameratestapp
//
//  Created by BTMani on 6/24/14.
//  Copyright (c) 2014 pavan krishnamurthy. All rights reserved.
//

#import "PKImagePickerViewController.h"
#import <AVFoundation/AVFoundation.h>
#import "AppDelegate.h"
#import "AddProductDetails.h"
#import <MobileCoreServices/UTCoreTypes.h>
#import <CTAssetsPickerController/CTAssetsPickerController.h>
#import <AssetsLibrary/AssetsLibrary.h>
#import "VideoRecordPage.h"
#import "VideoRecordingPage.h"
#import "VideoRecordingController.h"
#import "coverImageViewController.h"
#import <AVKit/AVKit.h>

#import <PhotosUI/PhotosUI.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>


@interface PKImagePickerViewController ()<CTAssetsPickerControllerDelegate,AVCapturePhotoCaptureDelegate,AVCaptureFileOutputRecordingDelegate,UIImagePickerControllerDelegate,PHPickerViewControllerDelegate>

@property(nonatomic,strong) AVCaptureSession *captureSession;
@property(nonatomic,strong) AVCapturePhotoOutput *stillPhotoOutput;
@property(nonatomic,strong) AVCapturePhotoSettings * avSettings;

@property(nonatomic,strong) AVCaptureDevice *captureDevice;
@property(nonatomic,strong) AVCaptureVideoPreviewLayer *captureVideoPreviewLayer;

//for video
@property (nonatomic, strong) AVCaptureDeviceInput *videoInput;
@property (nonatomic, strong) AVCaptureMovieFileOutput *movieFileOutput;



@property(nonatomic,assign) BOOL isCapturingImage;
@property (nonatomic,strong) UIScrollView *imageScrollView;
@property(nonatomic,strong) UIView *imageSelectedView;
@property(nonatomic,strong) UIImage *selectedImage;
@property(nonatomic,assign) BOOL isBackCamera;
@property(nonatomic,assign) BOOL isFlash;

@property(nonatomic,assign) int PageTypeValue;
@property(nonatomic, strong) UISegmentedControl *segmentedControl;
@property(nonatomic,assign) int time;
@property(nonatomic,assign) NSTimer* theTimer;

@end

@implementation PKImagePickerViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
    }
    return self;
}

#pragma mark -Initialize View
-(void)loadView
{
    self.view = [[[UIView alloc]initWithFrame:[UIScreen mainScreen].bounds] autorelease];
}

-(BOOL)prefersStatusBarHidden
{
    return YES;
}


-(BOOL)shouldAutorotate
{
    return NO;
}


- (void)viewDidLoad
{
    //Appearance
    _isFlash = FALSE;
    delegate.flashmode = NO;
    delegate.FrontCamera = NO;
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(becomeAppActive)
                                                 name:UIApplicationDidBecomeActiveNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                                selector:@selector(appInBackgroundMode)
                                                    name:UIApplicationWillResignActiveNotification object:nil];
    
    self.time = 0;
    [timelabel setHidden:true];
    
    [self configUI:(self.PageTypeValue)];
    
    
    [super viewDidLoad];
    
}



//- configUI

-(void)configUI:(int)val{
    
    
    [self.view setBackgroundColor:BackGroundColor];
    [self.view setBackgroundColor:[UIColor blackColor]];
    [self.view setContentMode:UIViewContentModeScaleAspectFill];
    /*
     @property(nonatomic,strong) AVCaptureSession *captureSession;
     @property(nonatomic,strong) AVCapturePhotoOutput *stillPhotoOutput;
     @property(nonatomic,strong) AVCapturePhotoSettings * avSettings;

     @property(nonatomic,strong) AVCaptureDevice *captureDevice;
     @property(nonatomic,strong) AVCaptureVideoPreviewLayer *captureVideoPreviewLayer;

     //for video
     @property (nonatomic, strong) AVCaptureDeviceInput *videoInput;
     @property (nonatomic, strong) AVCaptureMovieFileOutput *movieFileOutput;
     */
    
    //Initalization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    //Views
    UIView * headerView =[[[UIView alloc]init] autorelease];
    [headerView setBackgroundColor:clearcolor];
    [headerView setFrame:CGRectMake(0,0,delegate.windowWidth,64)];
    [self.view addSubview:headerView];
    
    //Add BottomView
    UIView *BottomView = [[UIView alloc]init];
    BottomView.backgroundColor = [UIColor blackColor];
    if (is_iPhoneX) {
        BottomView.frame = CGRectMake(0, delegate.windowHeight-190, delegate.windowWidth+50, 190);
    }else{
        BottomView.frame = CGRectMake(0, delegate.windowHeight-190, delegate.windowWidth, 190);
    }
    [self.view addSubview:BottomView];
    
    self.imageScrollView = [[[UIScrollView alloc]init] autorelease];
    self.imageScrollView.frame = CGRectMake(0,delegate.windowHeight-180,delegate.windowWidth,80);
    self.imageScrollView.backgroundColor = TransparentBlack;
    self.imageScrollView.userInteractionEnabled = YES;
    [self.view addSubview:self.imageScrollView];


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
        
        frontcamera = [[UIButton alloc]init];
        if (is_iPhoneX) {
            [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,27,45,40)];
        }else{
            [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,22,45,40)];
        }
        frontcamera.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
        [frontcamera setImage:[UIImage imageNamed:@"camChange.png"] forState:UIControlStateNormal];
        [frontcamera addTarget:self action:@selector(showFrontCamera:) forControlEvents:UIControlEventTouchUpInside];
        [frontcamera setBackgroundColor:[UIColor clearColor]];
        [frontcamera.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [self.view addSubview:frontcamera];
        
        flashbutton = [[UIButton alloc]init];
        if (is_iPhoneX) {
            [flashbutton setFrame:CGRectMake(delegate.windowWidth-55,27,45,40)];
        }else{
            [flashbutton setFrame:CGRectMake(delegate.windowWidth-40,27,45,40)];
        }
        flashbutton.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
        [flashbutton setImage:[UIImage imageNamed:@"takeflash.png"] forState:UIControlStateNormal];
    flashbutton.tintColor = whitecolor;
        [flashbutton addTarget:self action:@selector(flash:) forControlEvents:UIControlEventTouchUpInside];
        [flashbutton setBackgroundColor:[UIColor clearColor]];
        [flashbutton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [self.view addSubview:flashbutton];
    
        if (is_iPhoneX) {
            camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/2-40, delegate.windowHeight-105,80,80)];
        }else{
            camerabutton = [[UIButton alloc]initWithFrame:CGRectMake(CGRectGetWidth(self.view.bounds)/  2-40, delegate.windowHeight-95,80,80)];
        }
        [camerabutton setImage:[UIImage imageNamed:@"PKImageBundle.bundle/take-snap"] forState:UIControlStateNormal];
       
        [camerabutton setTintColor:[UIColor blueColor]];
        [camerabutton.layer setCornerRadius:20.0];
        [self.view addSubview:camerabutton];
    
    albumbutton = [[UIButton alloc]init];
    [albumbutton setFrame:CGRectMake(5,delegate.windowHeight-75,100,50)];
    [albumbutton setTitle:[delegate.languageDict objectForKey:@"gallery"] forState:UIControlStateNormal];
    [albumbutton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [albumbutton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
    [self.view addSubview:albumbutton];
 
    
    //add time label
    timelabel = [[UILabel alloc]init];
    
    [timelabel setFrame:CGRectMake(delegate.windowWidth/2 - 20, delegate.windowHeight/2 - 20,50,50)];
    [timelabel setFont:[UIFont fontWithName:appFontRegular size:50]];
    timelabel.textColor = [UIColor whiteColor];
    [self.view addSubview:timelabel];
    
   progressView = [[UIView alloc]init];
    [progressView setFrame:CGRectMake(30, (delegate.windowHeight - 150), (delegate.windowWidth - 60), 3)];
    [progressView setBackgroundColor:[UIColor whiteColor]];
    [self.view addSubview:progressView];
    
   
   
    
    
    if (val == 0){
        //photo page
        
        nextButton = [[UIButton alloc]init];
        [nextButton setFrame:CGRectMake(delegate.windowWidth-100,delegate.windowHeight-75,95,50)];
        [nextButton setTitle:[delegate.languageDict objectForKey:@"next"] forState:UIControlStateNormal];
        [nextButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [nextButton.titleLabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        [nextButton addTarget:self action:@selector(nextButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [nextButton.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [self.view addSubview:nextButton];
        
        [progressView setHidden:true];
        [Timer setHidden:true];
        [flashbutton setHidden:false];
        [self.segmentedControl setHidden:false];
        [albumbutton setHidden:false];
        [nextButton setHidden:false];
        [camerabutton setHidden:false];
        [frontcamera setHidden:false];
        [BottomView setHidden:false];
        
        [albumbutton addTarget:self action:@selector(showalbum:) forControlEvents:UIControlEventTouchUpInside];
        [camerabutton addTarget:self action:@selector(capturePhoto:) forControlEvents:UIControlEventTouchUpInside];
    }else if (val == 1){
        //config recordview
        
        //add timer button
        
        Timer = [[UIButton alloc]init];
        
        [Timer setFrame:CGRectMake(delegate.windowWidth - 60, delegate.windowHeight-230,45,34)];
        Timer.imageEdgeInsets = UIEdgeInsetsMake(5, 0, 8, 0);
        [Timer.imageView setContentMode:UIViewContentModeScaleAspectFit];
        [Timer setImage:[UIImage imageNamed:@"timer.png"] forState:UIControlStateNormal];
        Timer.tintColor = whitecolor;

        [self.view addSubview:Timer];
        
        //add time label
        timelabel = [[UILabel alloc]init];
        
        [timelabel setFrame:CGRectMake(delegate.windowWidth/2, delegate.windowHeight/2,50,50)];
        [timelabel setFont:[UIFont fontWithName:appFontRegular size:18]];
        timelabel.textColor = [UIColor whiteColor];
        [self.view addSubview:timelabel];

        
        //video page
        [progressView setHidden:false];
        [Timer setHidden:false];
        [flashbutton setHidden:false];
        [self.segmentedControl setHidden:false];
        [albumbutton setHidden:false];
        [nextButton setHidden:true];
        [camerabutton setHidden:false];
        [frontcamera setHidden:false];
        [BottomView setHidden:true];
        [self.imageScrollView setHidden:true];
        
        
        
        [albumbutton addTarget:self action:@selector(showVideoalbum:) forControlEvents:UIControlEventTouchUpInside];
        [camerabutton addTarget:self action:@selector(capturevideo:) forControlEvents:UIControlEventTouchUpInside];
        [Timer addTarget:self action:@selector(starttimer:) forControlEvents:UIControlEventTouchUpInside];
        
        
        
        
    }else if (val == 2){
        //timer page
//        [Timer setHidden:true];
        [progressView setHidden:true];
        [flashbutton setHidden:true];
        [self.segmentedControl setHidden:true];
        [albumbutton setHidden:true];
        [nextButton setHidden:true];
        [camerabutton setHidden:true];
        [frontcamera setHidden:true];
        [BottomView setHidden:true];
        [self.imageScrollView setHidden:true];
 
    }
}


- (void)segmentedControlValueChanged:(UISegmentedControl *)sender {
    // Handle segmented control value change
    NSLog(@"Selected Segment: %d", (int)sender.selectedSegmentIndex);
    self.PageTypeValue = (int)sender.selectedSegmentIndex;
    [self configUI:(self.PageTypeValue)];
    [self initialSetup:(self.PageTypeValue)];
}


-(void)initialSetup:(int)val{
    
    if (val == 0){
        //photo page
        self.captureSession = [[[AVCaptureSession alloc]init] autorelease];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

        if (is_iPhoneX) {
                   [cancel setFrame:CGRectMake(0,30,45,34)];
            [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,27,45,40)];
            [flashbutton setFrame:CGRectMake(delegate.windowWidth-55,27,45,40)];
               }else{
                   [cancel setFrame:CGRectMake(0,25,45,34)];
                   [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,22,45,40)];
                   [flashbutton setFrame:CGRectMake(delegate.windowWidth-40,27,45,40)];
               }
        _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
        [_captureSession removeInput:_captureSession.inputs.firstObject];
        self.stillPhotoOutput = [[AVCapturePhotoOutput alloc]init];
        AVCaptureDeviceInput * input = [[AVCaptureDeviceInput alloc] initWithDevice:self.captureDevice error:nil];
        self.isBackCamera = true;
        if ([_captureSession canAddInput:input]) {
            [_captureSession addInput:input];

            if ([_captureSession canAddOutput:self.stillPhotoOutput]) {
    //            self.stillPhotoOutput.isHighResolutionCaptureEnabled = true;
                [self.captureSession addOutput:self.stillPhotoOutput];
                
                
                self.captureVideoPreviewLayer = [[AVCaptureVideoPreviewLayer alloc]initWithSession:self.captureSession];
                self.captureVideoPreviewLayer.videoGravity = AVLayerVideoGravityResize;
                if (is_iPhoneX) {
                    self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth+50,delegate.windowHeight-190);
                }else{
                    self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight-190);
                    
                }
                
                [self.view.layer addSublayer:self.captureVideoPreviewLayer];
                
                self.captureSession.sessionPreset = AVCaptureSessionPresetPhoto;
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [self.captureSession startRunning];
                });
                
            }
        }
        
        
        [self.view bringSubviewToFront:cancel];
        [self.view bringSubviewToFront:camerabutton];
        
        [self.view bringSubviewToFront:frontcamera];
        [self.view bringSubviewToFront:flashbutton];
        
        [self.view bringSubviewToFront:_imageScrollView];
        [self.view bringSubviewToFront:self.segmentedControl];
        
    }else{
        self.captureSession = [[[AVCaptureSession alloc]init] autorelease];
        [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
        if (is_iPhoneX) {
                   [cancel setFrame:CGRectMake(0,30,45,34)];
            [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,27,45,40)];
            [flashbutton setFrame:CGRectMake(delegate.windowWidth-55,27,45,40)];
               }else{
                   [cancel setFrame:CGRectMake(0,25,45,34)];
                   [frontcamera setFrame:CGRectMake(delegate.windowWidth-105,22,45,40)];
                   [flashbutton setFrame:CGRectMake(delegate.windowWidth-40,27,45,40)];
               }
        _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
        [_captureSession removeInput:_captureSession.inputs.firstObject];
        self.stillPhotoOutput = [[AVCapturePhotoOutput alloc]init];
        AVCaptureDeviceInput * input = [[AVCaptureDeviceInput alloc] initWithDevice:self.captureDevice error:nil];
        self.isBackCamera = true;
        if ([_captureSession canAddInput:input]) {
            [_captureSession addInput:input];

            if ([_captureSession canAddOutput:self.stillPhotoOutput]) {
    //            self.stillPhotoOutput.isHighResolutionCaptureEnabled = true;
                [self.captureSession addOutput:self.stillPhotoOutput];
                
                
                self.captureVideoPreviewLayer = [[AVCaptureVideoPreviewLayer alloc]initWithSession:self.captureSession];
                self.captureVideoPreviewLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
                if (is_iPhoneX) {
                    self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth+50,delegate.windowHeight);
                }else{
                    self.captureVideoPreviewLayer.frame = CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight);
                }
                [self.view.layer addSublayer:self.captureVideoPreviewLayer];
                
                self.captureSession.sessionPreset = AVCaptureSessionPresetPhoto;
                dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                    [self.captureSession startRunning];
                });
                
            }
        }
        
        if (val == 1){
            //Video page
            [self.view bringSubviewToFront:cancel];
            [self.view bringSubviewToFront:camerabutton];
            
            [self.view bringSubviewToFront:progressView];
            
            [self.view bringSubviewToFront:flashbutton];
            [self.view bringSubviewToFront:frontcamera];
    //        [self.view bringSubviewToFront:_imageScrollView];
    //        [self.view bringSubviewToFront:nextButton];
            [self.view bringSubviewToFront:albumbutton];
            [self.view bringSubviewToFront:Timer];
            [self.view bringSubviewToFront:self.segmentedControl];
            [self.view bringSubviewToFront:timelabel];
        }else if (val == 2){
            //Timer Page
            [self.view bringSubviewToFront:cancel];
        }
    
    }

}

-(void)viewDidAppear:(BOOL)animated{
    NSLog(@"did appear camera");
}

//solaichanges

//-(void)viewWillAppear:(BOOL)animated
//{
//    NSLog(@"will appear camera");
//
//    [self setNeedsStatusBarAppearanceUpdate];
//    //Appearance
//    [UIApplication sharedApplication].statusBarHidden = NO;
//
//    [self.tabBarController.tabBar setHidden:YES];
//    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
//    [self.navigationController setNavigationBarHidden:YES];
//    
//    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
//    if(status == AVAuthorizationStatusAuthorized) {
//        NSLog(@"Granted access1");
//        //On Camera
////#if TARGET_OS_SIMULATOR
////#else
////        [self.captureSession startRunning];
////#endif
//        [[self.imageScrollView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
//        
//        //If no data in image array remove all in selected photo array
//        if([delegate.imageCapturedArray count]==0){
//            [delegate.selectedImageArray removeAllObjects];
//        }
//        
//        //Reload Image Views
//        [self settingImageView:delegate.imageCapturedArray];
//        
//        // authorized
//    } else if(status == AVAuthorizationStatusDenied){
//        // denied
//        NSLog(@"Granted access2");
//        
//        UIView *alertview = [[UIView alloc]init];
//        [alertview setFrame:CGRectMake(40, (delegate.windowHeight/3)+30, delegate.windowWidth-80, 150)];
//        [alertview.layer setCornerRadius:5];
//        alertview.layer.masksToBounds=YES;
//        [alertview setBackgroundColor:[UIColor whiteColor]];
//        [self.view addSubview:alertview];
//        
//        UILabel *tittlelabel = [[UILabel alloc]init];
//        [tittlelabel setText:[delegate.languageDict objectForKey:@"allow_access_camera"]];
//        // [tittlelabel setTextColor:[UIColor grayColor]];
//        [tittlelabel setTextAlignment:NSTextAlignmentCenter];
//        [tittlelabel setFont:ButtonFont];
//        [tittlelabel setFrame:CGRectMake(10,10,alertview.frame.size.width-20,20)];
//        [alertview addSubview:tittlelabel];
//        
//        UILabel *contentLabel = [[UILabel alloc]init];
//        [contentLabel setText:[delegate.languageDict objectForKey:@"Not have permission to access camera"]];
//        contentLabel.lineBreakMode = NSLineBreakByWordWrapping;
//        contentLabel.numberOfLines=0;
//        // [contentLabel setTextColor:[UIColor greenColor]];
//        [contentLabel setTextAlignment:NSTextAlignmentCenter];
//        [contentLabel setFont:SmallButtonFont];
//        [contentLabel setFrame:CGRectMake(10,tittlelabel.frame.size.height+tittlelabel.frame.origin.y+5,alertview.frame.size.width-20,40)];
//        [alertview addSubview:contentLabel];
//        
//        UIView *lineview = [[UIView alloc]init];
//        [lineview setFrame:CGRectMake(0, contentLabel.frame.size.height+contentLabel.frame.origin.y+25, alertview.frame.size.width, 1)];
//        [lineview setBackgroundColor:[UIColor grayColor]];
//        [alertview addSubview:lineview];
//        
//        UIButton *alertAction = [[UIButton alloc]init];
//        [alertAction setFrame:CGRectMake(0, lineview.frame.origin.y+10, alertview.frame.size.width, 30)];
//        [alertAction addTarget:self action:@selector(GoalertAction) forControlEvents:UIControlEventTouchUpInside];
//        [alertAction.titleLabel setFont:ButtonFont];
//        [alertAction setTitle:@"Allow" forState:UIControlStateNormal];
//        [alertAction setTitleColor:[UIColor blueColor] forState:UIControlStateNormal];
//        [alertview addSubview:alertAction];
//        
//        camerabutton.userInteractionEnabled=NO;
//        frontcamera.userInteractionEnabled=NO;
//        flashbutton.userInteractionEnabled=NO;
//        [nextButton setHidden:YES];
//        
//        
//        
//    } else if(status == AVAuthorizationStatusRestricted){
//        // restricted
//        NSLog(@"Granted access3");
//        
//    } else if(status == AVAuthorizationStatusNotDetermined){
//        // not determined
//        NSLog(@"Granted access4");
//        
//        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
//            if(granted){
//                NSLog(@"Granted access");
//            } else {
//                NSLog(@"Not granted access");
//            }
//        }];
//        
//        [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
//                    if (granted) {
//                        // Microphone enabled code
//                        NSLog(@"Granted access");
//                    }
//                    else {
//                        // Microphone disabled code
//                        NSLog(@"Not granted access");
//                    }
//                }];
//    }
//    
//    // Create segmented control
//    NSArray *segmentItems = @[[delegate.languageDict valueForKey:@"photo"], [delegate.languageDict valueForKey:@"video"]];
//       
//    self.segmentedControl = [[UISegmentedControl alloc] initWithItems:segmentItems];
//
//        // Set initial selected segment (optional)
//    NSLog(@"selectedURL-->%@",delegate.SelectVideoURL);
//    
//    
////    solaichanges
//    
////    if ([delegate.SelectVideoURL isEqualToString:@""] || (delegate.SelectVideoURL == nil)){
////        self.segmentedControl.selectedSegmentIndex = 1;
////        self.PageTypeValue = 1;
////    }else{
////        self.segmentedControl.selectedSegmentIndex = 0;
////        self.PageTypeValue = 0;
////    }
////
//    self.segmentedControl.selectedSegmentIndex = 0;
//    self.PageTypeValue = 0;
//    
//    self.segmentedControl.frame = CGRectMake(CGRectGetWidth(self.view.bounds)/ 2-75, delegate.windowHeight-230,150,30);
//    
//    self.segmentedControl.layer.cornerRadius = 70;
//    self.segmentedControl.backgroundColor = clearcolor;
//
//        // Add target action to handle value change
//        [self.segmentedControl addTarget:self
//                                  action:@selector(segmentedControlValueChanged:)
//                        forControlEvents:UIControlEventValueChanged];
//    [self.view addSubview:self.segmentedControl];
//    
//    
//    [self initialSetup:(self.PageTypeValue)];
//    [self configUI:(self.PageTypeValue)];
//    
//    [super viewWillAppear:YES];
//}

- (void)viewWillAppear:(BOOL)animated
{
    NSLog(@"will appear camera");

    [self setNeedsStatusBarAppearanceUpdate];
    [UIApplication sharedApplication].statusBarHidden = NO;

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    [self.navigationController setNavigationBarHidden:YES];
    
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if (status == AVAuthorizationStatusAuthorized) {
        NSLog(@"Granted access1");

        [[self.imageScrollView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];

        if ([delegate.imageCapturedArray count] == 0) {
            [delegate.selectedImageArray removeAllObjects];
        }

        [self settingImageView:delegate.imageCapturedArray];

    } else if (status == AVAuthorizationStatusDenied) {
        NSLog(@"Granted access2");

        UIView *alertview = [[UIView alloc] init];
        [alertview setFrame:CGRectMake(40, (delegate.windowHeight/3)+30, delegate.windowWidth-80, 150)];
        [alertview.layer setCornerRadius:5];
        alertview.layer.masksToBounds = YES;
        [alertview setBackgroundColor:[UIColor whiteColor]];
        [self.view addSubview:alertview];
        
        UILabel *tittlelabel = [[UILabel alloc] init];
        [tittlelabel setText:[delegate.languageDict objectForKey:@"allow_access_camera"]];
        [tittlelabel setTextAlignment:NSTextAlignmentCenter];
        [tittlelabel setFont:ButtonFont];
        [tittlelabel setFrame:CGRectMake(10,10,alertview.frame.size.width-20,20)];
        [alertview addSubview:tittlelabel];
        
        UILabel *contentLabel = [[UILabel alloc] init];
        [contentLabel setText:[delegate.languageDict objectForKey:@"Not have permission to access camera"]];
        contentLabel.lineBreakMode = NSLineBreakByWordWrapping;
        contentLabel.numberOfLines = 0;
        [contentLabel setTextAlignment:NSTextAlignmentCenter];
        [contentLabel setFont:SmallButtonFont];
        [contentLabel setFrame:CGRectMake(10, CGRectGetMaxY(tittlelabel.frame)+5, alertview.frame.size.width-20, 40)];
        [alertview addSubview:contentLabel];
        
        UIView *lineview = [[UIView alloc] init];
        [lineview setFrame:CGRectMake(0, CGRectGetMaxY(contentLabel.frame)+25, alertview.frame.size.width, 1)];
        [lineview setBackgroundColor:[UIColor grayColor]];
        [alertview addSubview:lineview];
        
        UIButton *alertAction = [[UIButton alloc] init];
        [alertAction setFrame:CGRectMake(0, CGRectGetMaxY(lineview.frame)+10, alertview.frame.size.width, 30)];
        [alertAction addTarget:self action:@selector(GoalertAction) forControlEvents:UIControlEventTouchUpInside];
        [alertAction.titleLabel setFont:ButtonFont];
        [alertAction setTitle:@"Allow" forState:UIControlStateNormal];
        [alertAction setTitleColor:[UIColor blueColor] forState:UIControlStateNormal];
        [alertview addSubview:alertAction];
        
        camerabutton.userInteractionEnabled = NO;
        frontcamera.userInteractionEnabled = NO;
        flashbutton.userInteractionEnabled = NO;
        [nextButton setHidden:YES];

    } else if (status == AVAuthorizationStatusRestricted) {
        NSLog(@"Granted access3");
        
    } else if (status == AVAuthorizationStatusNotDetermined) {
        NSLog(@"Granted access4");
        
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if (granted) {
                NSLog(@"Granted access");
            } else {
                NSLog(@"Not granted access");
            }
        }];
        
        [[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
            if (granted) {
                NSLog(@"Granted access");
            } else {
                NSLog(@"Not granted access");
            }
        }];
    }

    // ✅ Only photo mode — no segmented control
    self.PageTypeValue = 0; // photo mode
    [self initialSetup:self.PageTypeValue];
    [self configUI:self.PageTypeValue];
    
    [super viewWillAppear:YES];
}

-(void)becomeAppActive{
    NSLog(@"app active");
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [self.captureSession startRunning];
    });
   
}
-(void)appInBackgroundMode{
    NSLog(@"background mode");
    if([self.captureSession isRunning]){
        [self.captureSession stopRunning];
    }
}
-(void)viewWillDisappear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarHidden = NO;
    [super viewWillDisappear:YES];
}


#pragma mark - set video Timer

- (IBAction)starttimer:(id)sender {
    
    if ([delegate.SelectVideoURL isEqualToString:@""] || (delegate.SelectVideoURL == nil)){
        [self initialSetup:(2)];
        [self configUI:(2)];
        
        //Timer Config
        self.time = 5;
        [timelabel setHidden:false];
       
        _theTimer = [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(updateLabel:) userInfo:nil repeats:NO];
    }else{
        NSString * msg;

        msg = [delegate.languageDict objectForKey:@"Video_count_alert"];

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:nil
                                     message:msg
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
//            self.PageTypeValue = 0;
//            [self configUI:(self.PageTypeValue)];
//            [self initialSetup:(self.PageTypeValue)];
                                    }];
        [alert addAction:yesButton];

        [self presentViewController:alert animated:YES completion:nil];
    }
   
}


- (void)updateLabel:(NSTimer *)timer {
    timelabel.text = [NSString stringWithFormat:@"%d", self.time];
    self.time = self.time - 1;
    if (self.time == 0) {
        [_theTimer invalidate];
//                [timelabel performSelector:@selector(setText:) withObject:@"" afterDelay:1.0];
        
        [self performSelector:@selector(TimecompleteAct) withObject:nil afterDelay:1.0];
//        [self performSelectorOnMainThread:@selector(TimecompleteAct) withObject:nil waitUntilDone:YES];
        
        //Code for image shown at last second
    } else {
        _theTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(updateLabel:) userInfo:nil repeats:NO];
    }
  
}

-(void) TimecompleteAct
{
    dispatch_async(dispatch_get_main_queue(), ^{
        self.time = 0;
        delegate.VideoUploadType = @"camera";
        [timelabel setHidden:true];
        VideoRecordingPage *videoObj = [[VideoRecordingPage alloc]init];
        [self.navigationController pushViewController:videoObj animated:true];
    });
}

#pragma mark - set image in imagescroll

-(void) settingImageView:(NSMutableArray*) imagesArray
{
    [[self.imageScrollView subviews]makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i=0; i<[imagesArray count]; i++)
    {
        UIImageView * imagesView = [[[UIImageView alloc]init] autorelease];
        if (![[imagesArray objectAtIndex:i]isKindOfClass:[UIImage class]])
        {
            [imagesView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[imagesArray objectAtIndex:i] objectForKey:@"item_url_main_350"]]]];
        }
        else
        {
            [imagesView setImage:[imagesArray objectAtIndex:i]];
        }
        [imagesView setFrame:CGRectMake((i*74)+5,5,70,70)];
        [imagesView setContentMode:UIViewContentModeScaleAspectFill];
        [imagesView.layer setCornerRadius:3];
        imagesView.layer.masksToBounds=YES;
        [imagesView.layer setBorderWidth:1];
        [imagesView.layer setBorderColor:[UIColor whiteColor].CGColor
         ];
        [self.imageScrollView addSubview:imagesView];
        
        UIButton * selectedImgBtn = [[[UIButton alloc] init] autorelease];
        [selectedImgBtn setFrame:CGRectMake((i*74)+5,5,70,70)];
        [selectedImgBtn setTag:i];
        [selectedImgBtn addTarget:self action:@selector(selectImage:) forControlEvents:UIControlEventTouchUpInside];
        [selectedImgBtn setBackgroundColor:[UIColor clearColor]];
        if (![[imagesArray objectAtIndex:i]isKindOfClass:[UIImage class]])
        {
            if([delegate.selectedImageArray isEqual:[NSString stringWithFormat:@"%@",[imagesArray objectAtIndex:i]]]){
                [selectedImgBtn setImage:[UIImage imageNamed:@"CheckBoxWhite.png"] forState:UIControlStateNormal];
                [selectedImgBtn setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.5]];
            }
        }else{
            if([delegate.selectedImageArray containsObject:[imagesArray objectAtIndex:i]]){
                [selectedImgBtn setImage:[UIImage imageNamed:@"CheckBoxWhite.png"] forState:UIControlStateNormal];
                [[selectedImgBtn imageView] setContentMode: UIViewContentModeScaleAspectFit];
                selectedImgBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
                [selectedImgBtn setBackgroundColor:[UIColor colorWithRed:0 green:0 blue:0 alpha:0.5]];
            }
        }
        [self.imageScrollView addSubview:selectedImgBtn];
    }
    [self.imageScrollView setContentSize:CGSizeMake([imagesArray count]*74, 0)];
    [camerabutton setEnabled:YES];
}

-(void)addingNewImage:(NSMutableArray*)imagesArray
{
    UIImageView * imagesView = [[[UIImageView alloc]init] autorelease];
    [imagesView setImage:[imagesArray objectAtIndex:([imagesArray count]-1)]];
    [imagesView setFrame:CGRectMake((([imagesArray count]-1)*74)+5,5,70,70)];
    [imagesView.layer setCornerRadius:3];
    imagesView.layer.masksToBounds=YES;
    [imagesView.layer setBorderWidth:1];
    [imagesView.layer setBorderColor:[UIColor whiteColor].CGColor
     ];
    
    [imagesView setContentMode:UIViewContentModeScaleAspectFill];
    imagesView.layer.masksToBounds=YES;
    
    UIButton * selectedImgBtn = [[[UIButton alloc] init] autorelease];
    [selectedImgBtn setFrame:CGRectMake((([imagesArray count]-1)*74)+5,5,70,70)];
    [selectedImgBtn setTag:([imagesArray count]-1)];
    [selectedImgBtn addTarget:self action:@selector(selectImage:) forControlEvents:UIControlEventTouchUpInside];
    
    [self.imageScrollView addSubview:selectedImgBtn];
    [self.imageScrollView addSubview:imagesView];
    [self.imageScrollView setContentSize:CGSizeMake([imagesArray count]*74, 0)];
    [camerabutton setEnabled:YES];
}

#pragma mark - capture video via camera

-(IBAction)capturevideo:(id)sender{
    if ([delegate.SelectVideoURL isEqualToString:@""] || (delegate.SelectVideoURL == nil)){
        dispatch_async(dispatch_get_main_queue(), ^{
            VideoRecordingPage * videoObj = [[VideoRecordingPage alloc] init];
            delegate.VideoUploadType = @"camera";
    //        delegate.SelectVideoURL = videoURL;

        [self.navigationController pushViewController:videoObj animated:true];
        });
    }else{
        NSString * msg;

        msg = [delegate.languageDict objectForKey:@"Video_count_alert"];

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:nil
                                     message:msg
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
//            self.PageTypeValue = 0;
//
//            [self configUI:(self.PageTypeValue)];
//            [self initialSetup:(self.PageTypeValue)];
            
                                    }];
        [alert addAction:yesButton];

        [self presentViewController:alert animated:YES completion:nil];
    }
   
    
//    [self configUI:(3)];
//    [self initialSetup:(3)];
    
//    NSString *outputFilePath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"output.mov"];
//    NSURL *outputFileURL = [NSURL fileURLWithPath:outputFilePath];
//
//    [self.movieFileOutput startRecordingToOutputFileURL:outputFileURL recordingDelegate:self];
    
}

//- (IBAction)stopRecording:(id)sender {
//    [self.movieFileOutput stopRecording];
//}

//#pragma mark - AVCaptureFileOutputRecordingDelegate
//
//- (void)captureOutput:(AVCaptureFileOutput *)output didStartRecordingToOutputFileAtURL:(NSURL *)fileURL fromConnections:(NSArray<AVCaptureConnection *> *)connections{
//    NSLog(@"StartRecording");
//}
//
//- (void)fileOutput:(AVCaptureFileOutput *)output didFinishRecordingToOutputFileAtURL:(NSURL *)outputFileURL fromConnections:(NSArray<AVCaptureConnection *> *)connections error:(nullable NSError *)error {
//    if (error) {
//        NSLog(@"Error recording video: %@", error.localizedDescription);
//    } else {
//        NSLog(@"Video recorded successfully at %@", outputFileURL);
//        // You can save the recorded video or perform other actions here
//    }
//}

#pragma mark - Capture image via camera

-(IBAction)capturePhoto:(id)sender{
//    self.avSettings = [[AVCapturePhotoSettings alloc] init];
//    [self.stillPhotoOutput capturePhotoWithSettings:self.avSettings delegate:self];
    if([self.captureSession isRunning]){
        self.avSettings = [[AVCapturePhotoSettings alloc]init];
        if(self.isFlash){
            self.avSettings.flashMode = AVCaptureFlashModeOn;
        }
        else{
            self.avSettings.flashMode = AVCaptureFlashModeOff;
        }
        [self.stillPhotoOutput capturePhotoWithSettings:self.avSettings delegate:self];
    }
}
#pragma mark - AVCapturePhotoCaptureDelegate
/*-(void)captureOutput:(AVCapturePhotoOutput *)captureOutput didFinishProcessingPhotoSampleBuffer:(CMSampleBufferRef)photoSampleBuffer previewPhotoSampleBuffer:(CMSampleBufferRef)previewPhotoSampleBuffer resolvedSettings:(AVCaptureResolvedPhotoSettings *)resolvedSettings bracketSettings:(AVCaptureBracketedStillImageSettings *)bracketSettings error:(NSError *)error
{
    if (error) {
        NSLog(@"error : %@", error.localizedDescription);
    }
    
    if (photoSampleBuffer) {
        NSData *data = [AVCapturePhotoOutput JPEGPhotoDataRepresentationForJPEGSampleBuffer:photoSampleBuffer previewPhotoSampleBuffer:previewPhotoSampleBuffer];
        UIImage *image = [UIImage imageWithData:data];
        NSLog(@"check 2");
        
    }
} */

- (void)captureOutput:(AVCapturePhotoOutput *)output didFinishProcessingPhoto:(AVCapturePhoto *)photo error:(nullable NSError *)error
    API_AVAILABLE(ios(11.0)){
        NSData *imageData = [photo fileDataRepresentation];
        UIImage *image = [UIImage imageWithData:imageData];
        self.isCapturingImage = NO;
        self.selectedImage = image;
        [delegate.imageCapturedArray addObject:image];
        [self addingNewImage:delegate.imageCapturedArray];
        
        [delegate.selectedImageArray addObject:image];
        [self settingImageView:delegate.imageCapturedArray];
        imageData = nil;
   }
#pragma mark - Flash button action
-(IBAction)flash:(UIButton*)sender
{
    
    
    if ([self.captureDevice hasFlash]) {
       // if([self.captureDevice lockForConfiguration:nil]) {

//        if ([self.captureDevice isTorchActive]) {
//            [self.captureDevice setTorchMode:AVCaptureTorchModeOff];
//            [sender setTintColor:[UIColor grayColor]];
//            flashbutton.tintColor = whitecolor;
//            [sender setSelected:NO];
//        }else{
//            [self.captureDevice setTorchMode:AVCaptureTorchModeOn];
//            [sender setTintColor:[UIColor blueColor]];
//            [flashbutton setImage:[UIImage imageNamed:@"takeflash.png"] forState:UIControlStateNormal];
//            flashbutton.tintColor = AppThemeColor;
//            [sender setSelected:YES];
//        }
        if (self.isFlash) {
            _isFlash = FALSE;
            delegate.flashmode = NO;
            [sender setTintColor:[UIColor grayColor]];
            flashbutton.tintColor = whitecolor;
            [sender setSelected:NO];
        }else{
            _isFlash = TRUE;
            delegate.flashmode = YES;
            [sender setTintColor:[UIColor blueColor]];
            [flashbutton setImage:[UIImage imageNamed:@"takeflash.png"] forState:UIControlStateNormal];
            flashbutton.tintColor = AppThemeColor;
            [sender setSelected:YES];
        }
        [self.captureDevice unlockForConfiguration];
    }
    
    
}

#pragma mark - Front camera button action

-(IBAction)showFrontCamera:(id)sender
{
    
    if (self.isCapturingImage != YES) {
        if (self.isBackCamera) {
            _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionFront];
            self.isBackCamera = false;
            delegate.FrontCamera = YES;
            [flashbutton setHidden:YES];
        }else{
            _captureDevice = [AVCaptureDevice defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
            self.isBackCamera = true;
            delegate.FrontCamera = NO;
            [flashbutton setHidden:NO];
        }
        
        AVCaptureDeviceInput * newInput = [AVCaptureDeviceInput deviceInputWithDevice:self.captureDevice error:nil];
        for (AVCaptureInput * oldInput in self.captureSession.inputs) {
            [self.captureSession removeInput:oldInput];
        }
        [self.captureSession addInput:newInput];
        [self.captureSession commitConfiguration];
    }
  
}

#pragma mark - Gallery button action

-(IBAction)showalbum:(id)sender
{
   
    
    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status){
        dispatch_async(dispatch_get_main_queue(), ^{
            
            // init picker
            CTAssetsPickerController *picker = [[CTAssetsPickerController alloc] init];
            // set delegate
            picker.delegate = self;
            picker.showsSelectionIndex = YES;
            picker.showsEmptyAlbums = NO;
            NSPredicate *galleryPredicate = [NSPredicate predicateWithFormat:@"mediaType == %d", PHAssetMediaTypeImage];
            PHFetchOptions * fetchOption = [[PHFetchOptions alloc] init];
            fetchOption.predicate = galleryPredicate;
            picker.assetsFetchOptions = fetchOption;
            // Optionally present picker as a form sheet on iPad
            if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
                picker.modalPresentationStyle = UIModalPresentationFullScreen;
            picker.modalPresentationStyle = UIModalPresentationOverFullScreen;
            
            // present picker
            [self presentViewController: picker animated: YES completion: nil];
            
        });
    }];
    
    
}

-(IBAction)showVideoalbum:(id)sender
{
    if ([delegate.SelectVideoURL isEqualToString:@""] || (delegate.SelectVideoURL == nil)){
        
        
        UIImagePickerController *imagePicker = [[UIImagePickerController alloc] init];
        imagePicker.delegate = self;
        imagePicker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
        imagePicker.mediaTypes = @[(NSString *)kUTTypeMovie];
        imagePicker.allowsEditing = NO;
//        imagePicker.videoMaximumDuration = [delegate.video_max_size floatValue];
        [self presentViewController:imagePicker animated:YES completion:nil];
//           [self presentViewController:imagePicker animated:YES completion:nil];
         
        
        /* //PHPickerViewController
        [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status){
            dispatch_async(dispatch_get_main_queue(), ^{
                
                if (@available(iOS 14, *)) {
                    PHPickerConfiguration *config = [[PHPickerConfiguration alloc] init];
                    config.filter = [PHPickerFilter videosFilter];
                    config.selectionLimit = 1;
                    PHPickerViewController *picker = [[PHPickerViewController alloc] initWithConfiguration:config];
                    picker.delegate = self;
                    [self presentViewController:picker animated:YES completion:nil];
                } else {
                    // Fallback on earlier versions
                }
            });
        }];
         */
         
    }else{
        NSString * msg;

        msg = [delegate.languageDict objectForKey:@"Video_count_alert"];

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:nil
                                     message:msg
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
//            self.PageTypeValue = 0;
//            [self configUI:(self.PageTypeValue)];
//            [self initialSetup:(self.PageTypeValue)];
                                    }];
        [alert addAction:yesButton];

        [self presentViewController:alert animated:YES completion:nil];
    }
    
    
   
//    [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status){
//        dispatch_async(dispatch_get_main_queue(), ^{
//
//            // init picker
//            CTAssetsPickerController *picker = [[CTAssetsPickerController alloc] init];
//            // set delegate
//            picker.delegate = self;
//            picker.showsSelectionIndex = YES;
//
//            picker.showsEmptyAlbums = NO;
//            NSPredicate *galleryPredicate = [NSPredicate predicateWithFormat:@"mediaType == %d", PHAssetMediaTypeVideo];
//            PHFetchOptions * fetchOption = [[PHFetchOptions alloc] init];
//            fetchOption.predicate = galleryPredicate;
//            picker.assetsFetchOptions = fetchOption;
//            // Optionally present picker as a form sheet on iPad
//            if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad)
//                picker.modalPresentationStyle = UIModalPresentationFullScreen;
//            picker.modalPresentationStyle = UIModalPresentationOverFullScreen;
//
//            // present picker
//            [self presentViewController: picker animated: YES completion: nil];
//
//        });
//    }];
    
    
}


#pragma mark - close view

-(IBAction)cancel:(id)sender
{
    self.time = 0;
    [timelabel setHidden:true];
    
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIApplicationDidBecomeActiveNotification
                                                  object:nil];
    if ([delegate.imageCapturedArray count]!=0){
        if ([self.pkdelegate respondsToSelector:@selector(imageSelectionCancelled)]) {
            [self.pkdelegate imageSelectionCancelled];
        }
    }
    
    
    
    if((delegate.editFlag || delegate.editImageFlag) && !(self.isformVideoRecord))
    {
        [self.navigationController popViewControllerAnimated:NO];
    }
    else
    {
        /*if ([delegate.tabPostFrom isEqualToString:@"tab"]){
            [delegate.tabViewControllerObj.tabBarController selectTab:0];
        }else{
            [self.navigationController popToRootViewControllerAnimated:NO];
        } */
        [self.navigationController popToRootViewControllerAnimated:NO];

    }
}

#pragma mark - select Image

-(void) selectImage:(UIButton *) sender
{
    if(![delegate.selectedImageArray containsObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]]){
        [delegate.selectedImageArray addObject:[delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]];
    }else{
        for(int i=0;i<[delegate.selectedImageArray count];i++){
            if([[delegate.selectedImageArray objectAtIndex:i] isEqual: [delegate.imageCapturedArray objectAtIndex:(int) [sender tag]]]){
                [delegate.selectedImageArray removeObjectAtIndex:i];
            }
        }
    }
    if([delegate.imageCapturedArray count]>1){
        [self addingNewImage:delegate.imageCapturedArray];
    }
    [self settingImageView:delegate.imageCapturedArray];
}

#pragma mark - Move to Add product Page

-(void) nextButtonTapped:(id) sender
{
    if (!delegate.editFlag) {
        [delegate.addProductPhotos removeAllObjects];
    }

    NSLog(@"add prodct %lu selected %lu", (unsigned long)[delegate.addProductPhotos count],(unsigned long)[delegate.selectedImageArray count]);
    if ([delegate.addProductPhotos count]+[delegate.selectedImageArray count]<=5)
    {
        if([delegate.imageCapturedArray count]!=0)
        {
            if([delegate.imageCapturedArray count]==1){
                if([delegate.selectedImageArray count]==0){
                    [delegate.selectedImageArray addObject:[delegate.imageCapturedArray objectAtIndex:0]];
                }
            }
            if([delegate.selectedImageArray count]!=0){
                
              
                UINavigationController * vc = [delegate.tabViewControllerObj.tabBarController.viewControllers objectAtIndex:delegate.tabID];
                [delegate.addProductPhotos addObjectsFromArray:delegate.selectedImageArray];
                if (!delegate.editImageFlag)
                {
    
                    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                                    name:UIApplicationDidBecomeActiveNotification
                                                                  object:nil];
                    AddProductDetails * addProductObj = [[AddProductDetails alloc]initWithNibName:@"AddProductDetails" bundle:nil];
                    if ([delegate.tabPostFrom isEqualToString:@"tab"]) {
                        [self.navigationController pushViewController:addProductObj animated:true];
                    }else{
                        [vc pushViewController:addProductObj animated:YES];
                        [addProductObj release];
                    }
                
                }
                else if(delegate.editImageFlag)
                {
                    [self.navigationController popViewControllerAnimated:NO];
                }
            }else
            {
                UIAlertController *controller = [UIAlertController alertControllerWithTitle: [delegate.languageDict objectForKey:@"alert"] message:[delegate.languageDict objectForKey:@"Please Select images to continue"] preferredStyle: UIAlertControllerStyleAlert];
                UIAlertAction *alertAction = [UIAlertAction actionWithTitle: [delegate.languageDict objectForKey:@"ok"] style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
                }];
                [controller addAction: alertAction];
                [self presentViewController: controller animated: YES completion: nil];
            }
        }
        else
        {
            UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"]
                                                                                message:[delegate.languageDict objectForKey:@"Please add some images to continue"]
                                                                         preferredStyle: UIAlertControllerStyleAlert];
            UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                                  style: UIAlertActionStyleDestructive
                                                                handler: ^(UIAlertAction *action) {
                                                                    
                                                                }];
            [controller addAction: alertAction];
            [self presentViewController: controller animated: YES completion: nil];
        }
    }
    else
    {
        int eligible = 5-(int)[delegate.addProductPhotos count];
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[NSString stringWithFormat:@"%@ %d %@",[delegate.languageDict objectForKey:@"Only"],eligible,[delegate.languageDict objectForKey:@"Images are allowed to add"]]  preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok" style: UIAlertActionStyleDestructive handler: ^(UIAlertAction *action) {
        }];
        [controller addAction: alertAction];
        [self presentViewController: controller animated: YES completion: nil];
    }
}

//To USE Image Picker controller
#pragma mark - add image via Gallery
- (void)imagePickerController:(UIImagePickerController* )picker didFinishPickingMediaWithInfo:(NSDictionary* )info
{
    
    //MARK: Changes by Arun
    NSURL *videoURL = [info objectForKey:UIImagePickerControllerMediaURL];
    NSLog(@"videoURL %@-->", videoURL);
    [self dismissViewControllerAnimated:YES completion:^{
//        [delegate.imageCapturedArray addObject:self.selectedImage];
//        [self addingNewImage:delegate.imageCapturedArray];
        
        [self convertMOVtoMP4:videoURL completion:^(NSURL* convertedURL, NSError* error) {
            delegate.VideoUploadType = @"gallery";
            delegate.SelectVideoURL = [convertedURL absoluteString];
            NSLog(@"convertedURL %@-->", convertedURL);
            dispatch_async(dispatch_get_main_queue(), ^{
                
  //          VideoRecordPage * videoObj = [[VideoRecordPage alloc] init];
                
                coverImageViewController *coverImagePage = [[coverImageViewController alloc]init];
                coverImagePage.mediaURL = [NSURL URLWithString:delegate.SelectVideoURL];
//                [self.navigationController pushViewController:coverImagePage animated:true];
    //        delegate.SelectVideoURL = videoURL;

            [self.navigationController pushViewController:coverImagePage animated:true];
            });
        }];
        
        
    }];

}


#pragma mark - PHPickerViewControllerDelegate
//(PHPickerViewController return video can't to convert mp4) error -> The operation could not be completed
- (void)picker:(PHPickerViewController *)picker didFinishPicking:(NSArray<PHPickerResult *> *)results  API_AVAILABLE(ios(14)){
    [self dismissViewControllerAnimated:YES completion:nil];

    if (results.count == 0) {
        return; // No selection made
    }

    PHPickerResult *result = results.firstObject;
    NSItemProvider *itemProvider = result.itemProvider;

    if ([itemProvider hasItemConformingToTypeIdentifier:(NSString *)kUTTypeMovie]) {
        [itemProvider loadFileRepresentationForTypeIdentifier:(NSString *)kUTTypeMovie completionHandler:^(NSURL * _Nullable url, NSError * _Nullable error) {
            if (url) {
                // Convert the video to MP4 if necessary
                
                [self convertMOVtoMP4:url completion:^(NSURL* convertedURL, NSError* error){
                    NSLog(@"convertedURL video URL: %@", convertedURL);
                }];
//                [self convertVideoToMp4:url completion:^(NSURL *outputURL, NSError *error) {
//                    if (outputURL) {
//                        NSLog(@"Converted video URL: %@", outputURL);
//                        // Handle the converted MP4 video URL
//                    } else {
//                        NSLog(@"Error converting video: %@", error.localizedDescription);
//                    }
//                }];
            } else {
                NSLog(@"Error loading video: %@", error.localizedDescription);
            }
        }];
    }
}


- (void)convertMOVtoMP4:(NSURL* )movURL completion:(void (^)(NSURL* convertedURL, NSError *error))completion {
    AVURLAsset *sourceAsset = [AVURLAsset assetWithURL:movURL];
    
    // Create a temporary output file URL
    NSString *outputPath = [NSTemporaryDirectory() stringByAppendingPathComponent:@"output.mp4"];
    NSURL *outputURL = [NSURL fileURLWithPath:outputPath];
    
    // Check if the file already exists and remove it
    [[NSFileManager defaultManager] removeItemAtURL:outputURL error:nil];

    // Create export session
    AVAssetExportSession *exportSession = [[AVAssetExportSession alloc] initWithAsset:sourceAsset presetName:AVAssetExportPresetPassthrough];
    
    if (exportSession == nil) {
        NSError *error = [NSError errorWithDomain:@"stufful" code:0 userInfo:@{NSLocalizedDescriptionKey: @"Failed to create AVAssetExportSession"}];
        completion(nil, error);
        return;
    }

    exportSession.outputFileType = AVFileTypeMPEG4;
    exportSession.outputURL = outputURL;

    [exportSession exportAsynchronouslyWithCompletionHandler:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            switch (exportSession.status) {
                case AVAssetExportSessionStatusCompleted:
                    completion(outputURL, nil);
                    break;
                case AVAssetExportSessionStatusFailed:
                    if (exportSession.error) {
                        NSLog(@"Error domain: %@", exportSession.error.domain);
                        NSLog(@"Error code: %ld", (long)exportSession.error.code);
                        NSLog(@"Error userInfo: %@", exportSession.error.userInfo);
                        
                        // Additional logging for debugging
                        if ([exportSession.error.domain isEqualToString:AVFoundationErrorDomain]) {
                            switch (exportSession.error.code) {
                                case AVErrorDiskFull:
                                    NSLog(@"Disk full.");
                                    break;
                                case AVErrorUnknown:
                                    NSLog(@"Unknown error.");
                                    break;
                                    // Add more cases as needed for specific AVFoundation errors
                                default:
                                    break;
                            }
                        }
                    }
//                    NSLog(@"Export failed: %@", exportSession.error.localizedDescription);
//                    completion(nil, exportSession.error);
                    break;
                case AVAssetExportSessionStatusCancelled:
                    completion(nil, nil);
                    break;
                default:
                    break;
            }
        });
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}



-(void)GoalertAction
{
    [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];

//    [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString]];
}
/*
#pragma mark ELCImagePickerControllerDelegate Methods

- (void)elcImagePickerController:(ELCImagePickerController *)picker didFinishPickingMediaWithInfo:(NSArray *)info
{
    [self dismissViewControllerAnimated:YES completion:nil];
    //  NSMutableArray *images = [NSMutableArray arrayWithCapacity:[info count]];
    for (NSDictionary *dict in info) {
        if ([dict objectForKey:UIImagePickerControllerMediaType] == ALAssetTypePhoto){
            if ([dict objectForKey:UIImagePickerControllerOriginalImage]){
                self.selectedImage =[dict objectForKey:UIImagePickerControllerOriginalImage];
                [delegate.imageCapturedArray addObject:self.selectedImage];
                [self addingNewImage:delegate.imageCapturedArray];
                
            }
        }
    }
}

- (void)elcImagePickerControllerDidCancel:(ELCImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}
*/
- (void)assetsPickerController:(CTAssetsPickerController *)picker didFinishPickingAssets:(NSArray *)assets
{
    [picker dismissViewControllerAnimated:YES completion:nil];
    //  "<PHAsset: 0x1017dcfa0> C26271DF-382D-402F-95A8-91D90912ACBD/L0/001 mediaType=1/4, sourceType=1, (750x1334), creationDate=2017-10-12 11:13:42 +0000, location=0, hidden=0, favorite=0 ",
    
    
    // assets contains PHAsset objects.
    //    for (NSDictionary *dict in assets) {
    //        if ([dict objectForKey:UIImagePickerControllerMediaType] == ALAssetTypePhoto){
    //            if ([dict objectForKey:UIImagePickerControllerOriginalImage]){
    //                self.selectedImage =[dict objectForKey:UIImagePickerControllerOriginalImage];
    //                [delegate.imageCapturedArray addObject:self.selectedImage];
    //                [self addingNewImage:delegate.imageCapturedArray];
    //
    //            }
    //        }
    //    }
    
    
    if (self.PageTypeValue == 0){
        PHImageRequestOptions * requestOptions = [[PHImageRequestOptions alloc] init];
        requestOptions.resizeMode   = PHImageRequestOptionsResizeModeExact;
        requestOptions.deliveryMode = PHImageRequestOptionsDeliveryModeHighQualityFormat;
        
        // this one is key
        requestOptions.synchronous = true;
        
        //  self.assets = [NSMutableArray arrayWithArray:assets];
        PHImageManager *manager = [PHImageManager defaultManager];
        // Albumimages = [NSMutableArray arrayWithCapacity:[assets count]];
        
        // assets contains PHAsset objects.
        __block UIImage *ima;
        
        for (PHAsset *asset in assets) {
            // Do something with the asset
            
            [manager requestImageForAsset:asset
                               targetSize:PHImageManagerMaximumSize
                              contentMode:PHImageContentModeDefault
                                  options:requestOptions
                            resultHandler:^void(UIImage *image, NSDictionary *info) {
                                //retrive all  images
                                ima = image;
                                self.selectedImage =image;
                                [delegate.imageCapturedArray addObject:self.selectedImage];
                                [self addingNewImage:delegate.imageCapturedArray];
                                [delegate.selectedImageArray addObject:self.selectedImage];
                                [self settingImageView:delegate.imageCapturedArray];
                            }];
        }
        
        NSLog(@"assest %@",assets);
    }
    
//    else{
//        
//        for (PHAsset *asset in assets) {
//            // Do something with the asset
//            
//            NSLog(@"asset-->%@",asset);
//            PHImageManager *imageManager = [PHImageManager defaultManager];
//
//            // Request video data for the selected PHAsset
//            PHVideoRequestOptions *options = [[PHVideoRequestOptions alloc] init];
//            options.version = PHVideoRequestOptionsVersionCurrent;
//            options.deliveryMode = PHVideoRequestOptionsDeliveryModeHighQualityFormat;
//
//            [imageManager requestAVAssetForVideo:asset options:options resultHandler:^(AVAsset *asset, AVAudioMix *audioMix, NSDictionary *info) {
//                if ([asset isKindOfClass:[AVURLAsset class]]) {
//                    AVURLAsset *urlAsset = (AVURLAsset *)asset;
//                    NSURL *videoURL = urlAsset.URL;
//                    
//                    NSLog(@"URLAsset -->%@",urlAsset);
//                    
//                    NSString *VideoString = urlAsset.URL.absoluteString;
//
//                    // Handle the video URL as needed
//                    NSLog(@"Video URL: %@", videoURL);
//                    
////                    dispatch_async(dispatch_get_main_queue(), ^{
////                        AVPlayerViewController *playerViewController = [AVPlayerViewController new];
////                        AVPlayer *player = [[AVPlayer alloc] initWithURL:[NSURL fileURLWithPath:VideoString]];
////                        playerViewController.player = player;
////                        [self presentViewController:playerViewController animated:YES completion:^{
////                            [player play];
////                        }];
////                    });
//                    
//                    delegate.VideoUploadType = @"gallery";
//                    dispatch_async(dispatch_get_main_queue(), ^{
//                    VideoRecordPage * videoObj = [[VideoRecordPage alloc] init];
//                    delegate.SelectVideoURL = VideoString;
//                    
//                    [self.navigationController pushViewController:videoObj animated:true];
//                    });
//                    
//                }
//            }];
// 
//            
//            
//        }
//        
//        NSLog(@"assest %@",assets);
//    }
    
    
    
 
}
- (void)assetsPickerController:(CTAssetsPickerController *)picker didSelectAsset:(PHAsset *)asset;
{
    NSLog(@"%lu",(unsigned long)[picker.selectedAssets count]);
    
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
}

@end
