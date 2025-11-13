//
//  ExchangeDetailPage.m
//  HSJoysale
//
//  Created by BTMANI on 24/08/15.
//  Copyright (c) 2015 BTMANI. All rights reserved.
//

#import "ExchangeDetailPage.h"
#import "AppDelegate.h"
#import "JSON.h"
#import "BSLoader.h"
#import <AVFoundation/AVFoundation.h>
#import <MobileCoreServices/MobileCoreServices.h>
#import "ItemDetailPage.h"
#import "ProfileDetailPage.h"


#define exmessageMAX_LENGTH 500

@interface ExchangeDetailPage ()

@end

@implementation ExchangeDetailPage

- (void)viewDidLoad {
    
    //Initilization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
//    NSDictionary *properties = [NSDictionary dictionaryWithObjectsAndKeys:
//                                chatURL, NSHTTPCookieDomain,
//                                @"/", NSHTTPCookiePath,
//                                @"auth", NSHTTPCookieName,
//                                @"56cdea636acdf132", NSHTTPCookieValue,
//                                nil];
//    NSHTTPCookie *cookie = [NSHTTPCookie cookieWithProperties:properties];
//    NSArray *cookies = [NSArray arrayWithObjects:cookie, nil];
    //socketIO = [[SocketIO alloc] initWithDelegate:self];
    itemDetailArray = [NSMutableArray new];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardFrameDidChange:)
                                                 name:UIKeyboardWillChangeFrameNotification object:nil];
    previousString = [[NSMutableArray alloc]initWithCapacity:0];
    getChatMessageArray = [[NSMutableArray alloc]initWithCapacity:0];
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dateFormatter=[[NSDateFormatter alloc]init];
    
    chatIDValue = [[NSMutableArray alloc]init];
    [[BSLoader sharedInstance] setDefaultCircleSize:10];
    
    //Appearance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setBackgroundColor:[UIColor clearColor]];
    
    //Properties
    [typingView setHidden:YES];
    messageTextField.textContainerInset = UIEdgeInsetsMake(10, 10, 0, 20);
    [messageTextField setText:[delegate.languageDict objectForKey:@"writemessage"]];
    [messageTextField setTextColor:[UIColor lightGrayColor]];
    [chatView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-173)];
    
    
    // [typingLabel setText:[NSString stringWithFormat:@"%@ %@",[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"],[delegate.languageDict objectForKey:@"is_typing"]]];
    
//    [messageButton setTitle:[delegate.languageDict objectForKey:@"send"] forState:UIControlStateNormal];
    [messageButton setTitleColor:AppThemeColor forState:UIControlStateNormal];
    
    [typingLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
    [messageTextField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [messageTextField setFrame:CGRectMake(messageTextField.frame.origin.x+5, messageTextField.frame.origin.y, messageTextField.frame.size.width-55, messageTextField.frame.size.height)];
    [messageButton.titleLabel setFont:ButtonFont];
    messageButton.layer.masksToBounds=YES;
    messageButton.layer.cornerRadius=5;
    messageTextField.layer.masksToBounds=YES;
    messageTextField.layer.cornerRadius=7;
    
    
    //Fuctionalities
    
    [previousString addObject:@""];
    
    
    
    
    
    NSURL* url = [[NSURL alloc] initWithString:chatURL];
    SocketManager* manager = [[SocketManager alloc] initWithSocketURL:url config:@{@"log": @YES, @"compress": @YES}];
    socket = manager.defaultSocket;
    
    if (is_iPhoneX) {
        [messageView setFrame:CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth, 50)];
        [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-200)];

        
    }
    
    [socket on:@"exmessageTyping" callback:^(NSArray* data, SocketAckEmitter* ack) {
        [self receiveTypingEvent:data];
    }];
    [socket on:@"exmessage" callback:^(NSArray* data, SocketAckEmitter* ack) {
        [self receiveMessageEvent:data];
    }];
    [socket connect];
    
    [socket on:@"connect" callback:^(NSArray* data, SocketAckEmitter* ack) {
        NSLog(@"socket connected");
        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"joinid"];
        NSMutableArray *joinArray = [[NSMutableArray alloc]init];
        [joinArray addObject:dict];
        //[[joinArray objectAtIndex:0] setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"joinid"];
        [socket emit:@"exchangejoin" with:joinArray];
    }];
    
    
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"joinid"];
    [dateFormatter setLocale:[NSLocale currentLocale]];
    [dateFormatter setDateFormat:@"MMM dd, YYYY"];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [messageTextField setTextAlignment:NSTextAlignmentRight];
        [messageButton setFrame:CGRectMake(10, messageButton.frame.origin.y, messageButton.frame.size.width, messageButton.frame.size.height)];
        [messageTextField setFrame:CGRectMake(messageButton.frame.size.width+18, messageTextField.frame.origin.y, messageTextField.frame.size.width, messageTextField.frame.size.height)];
    }
    
    //Function call
    [self setupExchangeDetaiPage];
    [self settingFrameToSubviews];
    [self performSelectorOnMainThread:@selector(getChatId) withObject:nil waitUntilDone:YES];
    [self performSelectorOnMainThread:@selector(getMessageDetails) withObject:nil waitUntilDone:YES];
    
    [typingLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
    [messageTextField setFont:[UIFont fontWithName:appFontRegular size:17]];
    [messageButton.titleLabel setFont:ButtonFont];
    
    delegate.currentChater = [delegate.receiverdataArray objectAtIndex:7];
    [self loadingIndicator];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    
    [super viewDidLoad];
}
-(void)viewWillAppear:(BOOL)animated
{
    [self.navigationController setNavigationBarHidden:NO];
    
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.view setBackgroundColor:[UIColor clearColor]];
//    [delegate tabbarFrameHide];
    
    [self barButtonFunction];
    
}

-(void) settingFrameToSubviews
{
    // [typingLabel setText:[NSString stringWithFormat:@"%@ %@",[delegate.receiverdataArray objectAtIndex:7],[delegate.languageDict objectForKey:@"is_typing"]]];
    
    BSLoadingView*Dotloader=[[BSLoader sharedInstance] showLoaderInframe:CGRectMake((typingView.frame.size.width/2)-25, 0, 50, 25)];
    
    [typingView addSubview:Dotloader];
    
    [NSTimer scheduledTimerWithTimeInterval:5.0 repeats:NO block:^(NSTimer * _Nonnull timer) {
        
        [[BSLoader sharedInstance] hideLoader:Dotloader];
    }];
    
    UIView *iconView = [[UIView alloc] init];
    [iconView setFrame:CGRectMake(messageTextField.frame.origin.x+messageTextField.frame.size.width-20, messageTextField.frame.origin.y, 70, messageTextField.frame.size.height)];
    [iconView setBackgroundColor:[UIColor whiteColor]];
    iconView.layer.cornerRadius=7;
    [messageView addSubview:iconView];
    
    UIButton *addImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [addImgBtn setBackgroundColor:clearcolor];
    [addImgBtn setFrame:CGRectMake(0,5,40,40)];
    addImgBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [addImgBtn setImage:[UIImage imageNamed:@"Insert_Img.png"] forState:UIControlStateNormal];
    [addImgBtn setImage:[UIImage imageNamed:@"Insert_Img.png"] forState:UIControlStateHighlighted];
    [addImgBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [addImgBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [addImgBtn addTarget:self action:@selector(addImgBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [iconView addSubview:addImgBtn];
    
    UIButton *locationShareBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [locationShareBtn setBackgroundColor:clearcolor];
    [locationShareBtn setFrame:CGRectMake(addImgBtn.frame.size.width-10,5,40,40)];
    locationShareBtn.imageEdgeInsets = UIEdgeInsetsMake(10, 10, 10, 10);
    [locationShareBtn setImage:[UIImage imageNamed:@"location_share.png"] forState:UIControlStateNormal];
    [locationShareBtn setImage:[UIImage imageNamed:@"location_share.png"] forState:UIControlStateHighlighted];
    [locationShareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [locationShareBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [locationShareBtn addTarget:self action:@selector(locationShareBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [iconView addSubview:locationShareBtn];
}

-(void)locationShareBtnTapped
{
    CLAuthorizationStatus status = [CLLocationManager authorizationStatus];
    // If the status is denied or only granted for when in use, display an alert
    if ( status == kCLAuthorizationStatusDenied) {
        NSString *title;
        title = [delegate.languageDict valueForKey:@"alert"];
        NSString *message = [delegate.languageDict valueForKey:@"location_permission"];
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:title
                                     message:message
                                     preferredStyle:UIAlertControllerStyleAlert];
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Settings"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];
                                        
                                    }];
        [alert addAction:yesButton];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict objectForKey:@"cancel"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       //Handle no, thanks button
                                   }];
        [alert addAction:noButton];
        
        [self.navigationController presentViewController:alert animated:true completion:nil];
        
    }else{
    PickLocation * locationMapViewObj =[[PickLocation alloc]initWithNibName:@"PickLocation" bundle:nil];
    locationMapViewObj.view_from = @"chat";
    locationMapViewObj.delegate = self;
    [self.navigationController pushViewController:locationMapViewObj animated:NO];
    [locationMapViewObj release];
    }
}

-(void)dismissWithLocation:(NSString *)address lat:(CGFloat)lat lng:(CGFloat)lng{
    [self renderSnapshotForLocation:lat lng:lng];
}
-(void)addImgBtnTapped
{
  
    UIAlertController *actionSheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"cancel"] style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) {
        
        // Cancel button tappped.
        
        [self dismissViewControllerAnimated:YES completion:^{
        }];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"camera"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        
        [self cameraBtnTapped];
    }]];
    
    [actionSheet addAction:[UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"gallery"] style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        
        // OK button tapped.
        [self galleryBtnTapped];
    }]];
    // Present action sheet.
    [self presentViewController:actionSheet animated:YES completion:nil];
}

-(void)cameraBtnTapped
{
    
    AVAuthorizationStatus status = [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
    if(status == AVAuthorizationStatusAuthorized) {
        if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypeCamera]) {
            NSArray *media = [UIImagePickerController
                              availableMediaTypesForSourceType: UIImagePickerControllerSourceTypeCamera];
            
            if ([media containsObject:(NSString*)kUTTypeImage] == YES) {
                UIImagePickerController *picker = [[UIImagePickerController alloc] init];
                picker.sourceType = UIImagePickerControllerSourceTypeCamera;
                //picker.cameraCaptureMode = UIImagePickerControllerCameraCaptureModePhoto;
                [picker setMediaTypes:[NSArray arrayWithObject:(NSString *)kUTTypeImage]];
                
                picker.delegate = self;
                picker.navigationBar.barStyle = UIBarStyleDefault;
                [self presentViewController:picker animated:YES completion:Nil];
                //[picker release];
                
            }
            else {

                UIAlertController * alert = [UIAlertController
                                             alertControllerWithTitle:@"Unsupported!"
                                             message:@"Camera does not support photo capturing."
                                             preferredStyle:UIAlertControllerStyleAlert];
                
                UIAlertAction* yesButton = [UIAlertAction
                                            actionWithTitle:@"ok"
                                            style:UIAlertActionStyleDefault
                                            handler:^(UIAlertAction * action) {
                                                
                                            }
                                            ];
                [alert addAction:yesButton];
                [self presentViewController:alert animated:YES completion:nil];
            }
            
        }
        else
        {

            UIAlertController * alert = [UIAlertController
                                         alertControllerWithTitle:@"Unavailable!"
                                         message:@"This device does not have a camera."
                                         preferredStyle:UIAlertControllerStyleAlert];
            
            UIAlertAction* yesButton = [UIAlertAction
                                        actionWithTitle:@"ok"
                                        style:UIAlertActionStyleDefault
                                        handler:^(UIAlertAction * action) {
                                            
                                        }
                                        ];
            [alert addAction:yesButton];
            [self presentViewController:alert animated:YES completion:nil];
        }
    } else if(status == AVAuthorizationStatusDenied){
        // denied
        NSLog(@"Granted access2");

        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict objectForKey:@"allow_access_camera"]
                                     message:[delegate.languageDict objectForKey:@"Not have permission to access camera"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:@"Allow"
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        //Handle your yes please button action here
                                        [[UIApplication sharedApplication] openURL:[NSURL  URLWithString:UIApplicationOpenSettingsURLString] options:@{} completionHandler:nil];

                                    }];
        [alert addAction:yesButton];
        
        [self presentViewController:alert animated:YES completion:nil];
        
        
    } else if(status == AVAuthorizationStatusRestricted){
        // restricted
        NSLog(@"Granted access3");
        
    } else if(status == AVAuthorizationStatusNotDetermined){
        // not determined
        NSLog(@"Granted access4");
        
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            if(granted){
                NSLog(@"Granted access");
            } else {
                NSLog(@"Not granted access");
            }
        }];
    }
    
    
}

#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    _multiColorLoader=[[BLMultiColorLoader alloc]init];
    _multiColorLoader.lineWidth = 4.0;
    _multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [_multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [_multiColorLoader startAnimation];
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view addSubview:_multiColorLoader];
}
-(void) startLoadig
{
    [_multiColorLoader setHidden:NO];
    [_multiColorLoader startAnimation];
    [self.view setUserInteractionEnabled:NO];
    
}
-(void) stopLoading
{
    [_multiColorLoader setHidden:YES];
    [_multiColorLoader stopAnimation];
    [self.view setUserInteractionEnabled:YES];
}
-(void) galleryBtnTapped
{
    UIImagePickerController *picker ;
    picker = [[UIImagePickerController alloc] init];
    picker.delegate = self;
    
    if([UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary])
    {
        picker.sourceType = UIImagePickerControllerSourceTypePhotoLibrary;
    }
    else
    {
        picker.sourceType = UIImagePickerControllerSourceTypeSavedPhotosAlbum;
    }
    
    [self presentViewController:picker animated:YES completion:nil];
}


-(void) imagePickerController:(UIImagePickerController *)picker    didFinishPickingMediaWithInfo:(NSDictionary *)info
{
    UIImage *image;
    image=(UIImage *)[info valueForKey:UIImagePickerControllerOriginalImage];
    [self dismissViewControllerAnimated:YES completion:^{
        
        [delegate.chatImgarray replaceObjectAtIndex:0 withObject:image];
        NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
        [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
        [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
        [messagedetaildict setObject:image forKey:@"upload_image"];
        
        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
        [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
        NSMutableDictionary *dict = [NSMutableDictionary new];
        [dict setObject:messagedetaildict forKey:@"message"];
        [dict setObject:@"image" forKey:@"type"];
        [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"receiver"];
        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"sender"];
        [getChatMessageArray addObject:dict];
        [chatTableView reloadData];
        if ([getChatMessageArray count]>0)
        {
            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        }
        int selectedIndex = (int)[getChatMessageArray count];
        UIImage *image=[self scaleAndRotateImage:[delegate.chatImgarray objectAtIndex:0]];
        [self encodePhotoInBackground:image :selectedIndex];
        
    }];
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

-(void)imageUpload
{
    //    [self startLoadig];
    //    ImgChatFlag = YES;
    //    // delegate.ChatImgURL = imageUrl;
    //
    //    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    //
    //    //send first, User untyped--> user typing hide on otherside
    //
    //    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    //    [messagedict setObject:@"untype" forKey:@"message"];
    //    [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    //    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    ////    [socketIO sendEvent:@"messageTyping" withData:messagedict];
    //
    //    //Before send > check validation
    //
    //    NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
    //    NSDate * currentDate = [NSDate date];
    //    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    //
    //    //[messagedetaildict setObject:messageTextField.text forKey:@"message"];
    //    [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    //    [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    //    //            [messagedetaildict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
    //    [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
    //
    //    [dict setObject:messagedetaildict forKey:@"message"];
    //    [dict setObject:@"image" forKey:@"type"];
    //    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    //    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
    //    [socketIO sendEvent:@"message" withData:dict];
    //    [self sendappendingData:dict];
    //
    //    NSLog(@"%@",dict);
    //
    //    //[self performSelectorInBackground:@selector(encodePhotoInBackground:) withObject:[self scaleAndRotateImage:[delegate.chatImgarray objectAtIndex:0]],3];
    
    
    
}
#pragma mark Rotate
- (UIImage *)scaleAndRotateImage:(UIImage *)image
{
    int kMaxResolution = 640; // Or whatever
    CGImageRef imgRef = image.CGImage;
    CGFloat width = CGImageGetWidth(imgRef);
    CGFloat height = CGImageGetHeight(imgRef);
    CGAffineTransform transform = CGAffineTransformIdentity;
    CGRect bounds = CGRectMake(0, 0, width, height);
    if (width > kMaxResolution || height > kMaxResolution)
    {
        CGFloat ratio = width/height;
        if (ratio > 1)
        {
            bounds.size.width = kMaxResolution;
            bounds.size.height = roundf(bounds.size.width / ratio);
        }
        else
        {
            bounds.size.height = kMaxResolution;
            bounds.size.width = roundf(bounds.size.height * ratio);
        }
    }
    CGFloat scaleRatio = bounds.size.width / width;
    CGSize imageSize = CGSizeMake(CGImageGetWidth(imgRef), CGImageGetHeight(imgRef));
    CGFloat boundHeight;
    UIImageOrientation orient = image.imageOrientation;
    switch(orient) {
            
        case UIImageOrientationUp: //EXIF = 1
            transform = CGAffineTransformIdentity;
            break;
            
        case UIImageOrientationUpMirrored: //EXIF = 2
            transform = CGAffineTransformMakeTranslation(imageSize.width, 0.0);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            break;
            
        case UIImageOrientationDown: //EXIF = 3
            transform = CGAffineTransformMakeTranslation(imageSize.width, imageSize.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationDownMirrored: //EXIF = 4
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.height);
            transform = CGAffineTransformScale(transform, 1.0, -1.0);
            break;
            
        case UIImageOrientationLeftMirrored: //EXIF = 5
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, imageSize.width);
            transform = CGAffineTransformScale(transform, -1.0, 1.0);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationLeft: //EXIF = 6
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(0.0, imageSize.width);
            transform = CGAffineTransformRotate(transform, 3.0 * M_PI / 2.0);
            break;
            
        case UIImageOrientationRightMirrored: //EXIF = 7
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeScale(-1.0, 1.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
            
        case UIImageOrientationRight: //EXIF = 8
            boundHeight = bounds.size.height;
            bounds.size.height = bounds.size.width;
            bounds.size.width = boundHeight;
            transform = CGAffineTransformMakeTranslation(imageSize.height, 0.0);
            transform = CGAffineTransformRotate(transform, M_PI / 2.0);
            break;
        default:
            [NSException raise:NSInternalInconsistencyException format:@"Invalid image orientation"];
    }
    UIGraphicsBeginImageContext(bounds.size);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (orient == UIImageOrientationRight || orient == UIImageOrientationLeft) {
        CGContextScaleCTM(context, -scaleRatio, scaleRatio);
        CGContextTranslateCTM(context, -height, 0);
    }
    else {
        CGContextScaleCTM(context, scaleRatio, -scaleRatio);
        CGContextTranslateCTM(context, 0, -height);
    }
    
    CGContextConcatCTM(context, transform);
    
    CGContextDrawImage(UIGraphicsGetCurrentContext(), CGRectMake(0, 0, width, height), imgRef);
    UIImage *imageCopy = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return imageCopy;
}

#pragma mark  Upload Img Data

- (void)encodePhotoInBackground:(UIImage*)image :(int)selectedIndex
{
    CGFloat compression = 0.9f;
    CGFloat maxCompression = 0.1f;
    int maxFileSize = 250*500;
    NSData *imageData = UIImageJPEGRepresentation(image, compression);
    while ([imageData length] > maxFileSize && compression > maxCompression)
    {
        compression -= 0.1;
        imageData = UIImageJPEGRepresentation(image, compression);
    }
    //[self performSelectorOnMainThread:@selector(saveImageData:) withObject:imageData waitUntilDone:NO];
    [self saveImageData:imageData :selectedIndex];
}

- (void)saveImageData:(NSData*)imageData :(int)selectedIndex
{
    UIImage * image = [UIImage imageWithData:imageData];
    //    [self startLoading];
    [self uploadImages:image :selectedIndex];
}



- (void) uploadImages:(UIImage *)img :(int)selectIndex
{
    NSMutableDictionary* _params = [[NSMutableDictionary alloc] init];
    [_params setObject:@"chat" forKey:@"type"];
    
    NSLog(@"%@",_params);
    
    // the boundary string : a random string, that will not repeat in post data, to separate post data fields.
    NSString *BoundaryConstant = @"----------V2ymHFg03ehbqgZCaKO6jy";
    
    // string constant for the post parameter 'file'. My server uses this name: `file`. Your's may differ
    NSString* FileParamConstant = @"images";
    
    // the server url to which the image (or the media) is uploaded. Use your server url here
    NSURL* requestURL = [NSURL URLWithString:uploadImageURL];
    
    // create request
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] init];
    [request setCachePolicy:NSURLRequestReloadIgnoringLocalCacheData];
    [request setHTTPShouldHandleCookies:NO];
    [request setTimeoutInterval:30];
    [request setHTTPMethod:@"POST"];
    
    // set Content-Type in HTTP header
    NSString *contentType = [NSString stringWithFormat:@"multipart/form-data; boundary=%@", BoundaryConstant];
    [request setValue:contentType forHTTPHeaderField: @"Content-Type"];
    
    // post body
    NSMutableData *body = [NSMutableData data];
    
    // add params (all params are strings)
    for (NSString *param in _params) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n", param] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"%@\r\n", [_params objectForKey:param]] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    // add image data
    NSData *imageData = UIImageJPEGRepresentation(img, 1.0);
    if (imageData) {
        [body appendData:[[NSString stringWithFormat:@"--%@\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"image.jpg\"\r\n", FileParamConstant] dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:[@"Content-Type: image/jpeg\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding]];
        [body appendData:imageData];
        [body appendData:[[NSString stringWithFormat:@"\r\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    }
    
    [body appendData:[[NSString stringWithFormat:@"--%@--\r\n", BoundaryConstant] dataUsingEncoding:NSUTF8StringEncoding]];
    
    // setting the body of the post to the reqeust
    [request setHTTPBody:body];
    
    // set the content-length
    NSString *postLength = [NSString stringWithFormat:@"%lu", (unsigned long)[body length]];
    [request setValue:postLength forHTTPHeaderField:@"Content-Length"];
    
    // set URL
    [request setURL:requestURL];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error)
                                      {
                                          dispatch_async(dispatch_get_main_queue(), ^{
                                              
                                              NSError *parseError = nil;
                                              NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                                              NSLog(@"responseDictionary-> %@",responseDictionary);
                                              delegate.ChatImgURL = [[responseDictionary objectForKey:@"Image"] objectForKey:@"View_url"];
                                              NSMutableDictionary *tempArray = [NSMutableDictionary new];
                                              [tempArray addEntriesFromDictionary:[getChatMessageArray objectAtIndex:selectIndex-1]];
                                              [[tempArray objectForKey:@"message"]setObject:[[responseDictionary objectForKey:@"Image"] objectForKey:@"View_url"] forKey:@"upload_image"];
                                              [getChatMessageArray replaceObjectAtIndex:selectIndex-1 withObject:tempArray];
                                              
                                              [chatTableView reloadData];
                                              if ([getChatMessageArray count]>0)
                                              {
                                                  NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                                                  [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
                                              }
                                              
                                              
                                              [self performSelectorOnMainThread:@selector(imageSendToSettingApi:) withObject:responseDictionary waitUntilDone:YES];
                                              
                                          });
                                      }];
    [dataTask resume];
    
}


-(void)imageSendToSettingApi:(NSMutableDictionary *)imageDict
{
    /* ImgChatFlag = YES;
     // delegate.ChatImgURL = imageUrl;
     
     NSMutableDictionary *dict = [NSMutableDictionary dictionary];
     
     //send first, User untyped--> user typing hide on otherside
     
     NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
     [messagedict setObject:@"untype" forKey:@"message"];
     [messagedict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
     [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
     [socketIO sendEvent:@"messageTyping" withData:messagedict];
     
     //Before send > check validation
     
     NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
     NSDate * currentDate = [NSDate date];
     time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
     
     //[messagedetaildict setObject:messageTextField.text forKey:@"message"];
     [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
     [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
     //            [messagedetaildict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];//photo
     [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];//photo
     
     [dict setObject:messagedetaildict forKey:@"message"];
     [dict setObject:@"image" forKey:@"type"];
     [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
     [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"senderId"];
     [socketIO sendEvent:@"message" withData:dict];
     [self sendappendingData:dict];
     
     
     NSLog(@"%@",dict);*/
    NSString *imageUrl = [[imageDict objectForKey:@"Image"]objectForKey:@"Name"];
    NSString *viewUrl  = [[imageDict objectForKey:@"Image"]objectForKey:@"View_url"];
    
    NSMutableDictionary *messagedict = [[NSMutableDictionary alloc]init];
    time_t unixTime1 = (time_t) [[NSDate date] timeIntervalSince1970];
    
    [messagedict setObject:@"" forKey:@"message"];
    [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    [messagedict setObject:@"image" forKey:@"type"];
    [messagedict setObject:viewUrl forKey:@"view_url"];
    [messagedict setObject:@"2" forKey:@"messageContent"];
    [messagedict setObject:@"" forKey:@"lat"];
    [messagedict setObject:@"" forKey:@"lon"];
    
    NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
    //        [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];
    [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime1] forKey:@"chatTime"];
    
    [dict setObject:messagedict forKey:@"message"];
    [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"] forKey:@"sourceId"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:dict];
    [socket emit:@"exmessage" with:msgArray];
    
    
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=image&message=&created_date=%ld&source_id=%@&current_latitude=&current_longitude=&image_url=%@&chat_type=exchange",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],unixTime,[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"],imageUrl];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [messageTextField setText:@""];
                    [messageTextField resignFirstResponder];
                    [getChatMessageArray removeAllObjects];
                    [self performSelectorOnMainThread:@selector(getMessageDetails) withObject:nil waitUntilDone:YES];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

#pragma mark - Navigation Bar Items

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
    CALayer *bottomBorder = [CALayer layer];

        bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

        bottomBorder.backgroundColor = navbor.CGColor;
          [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
//    if(delegate.latlongFlag)
//    {
//        delegate.latlongFlag=NO;
//        [self performSelectorOnMainThread:@selector(renderSnapshotForLocation) withObject:nil waitUntilDone:YES];
//    }
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict valueForKey:@"Exchange Details"]];
    [titleLabel setTextColor:BlackTextColor];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(55+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentLeft];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark  Back Button Action

-(void)backBtnClicked
{
    //[socketIO disconnect];
        [messageTextField resignFirstResponder];
        delegate.currentChater = @"";
        [self.navigationController popViewControllerAnimated:YES];

   
}


- (void)renderSnapshotForLocation:(CGFloat )lat lng:(CGFloat)lng
{
    [self locationSendToSocket:lat lng:lng];
    NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
    [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
    
    NSString *latEiffelTower = [NSString stringWithFormat:@"%f",lat];
    
    NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",lng];
    [messagedetaildict setObject:latEiffelTower forKey:@"latitude"];
    [messagedetaildict setObject:lngEiffelTower forKey:@"longitude"];
    
    NSMutableDictionary *dict = [NSMutableDictionary new];
    [dict setObject:messagedetaildict forKey:@"message"];
    [dict setObject:@"share_location" forKey:@"type"];
    [dict setObject:[delegate.receiverdataArray objectAtIndex:1] forKey:@"receiver"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"sender"];
    [getChatMessageArray addObject:dict];
    [chatTableView reloadData];
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    time_t unixTime1 = (time_t) [[NSDate date] timeIntervalSince1970];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=share_location&message=&created_date=%ld&source_id=%@&current_latitude=%f&current_longitude=%f&image_url=&chat_type=exchange",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],unixTime1,[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"],lat,lng];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
        }
    }];
    [dataTask resume];
}

-(void)locationSendToSocket:(CGFloat )lat lng:(CGFloat)lng
{
    NSString *latEiffelTower = [NSString stringWithFormat:@"%f",lat];
    
    NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",lng];
    
    
    
    NSMutableDictionary *messagedict = [[NSMutableDictionary alloc]init];
    time_t unixTime1 = (time_t) [[NSDate date] timeIntervalSince1970];
    
    [messagedict setObject:@"" forKey:@"message"];
    [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
    [messagedict setObject:@"share_location" forKey:@"type"];
    [messagedict setObject:@"" forKey:@"view_url"];
    [messagedict setObject:@"3" forKey:@"messageContent"];
    [messagedict setObject:latEiffelTower forKey:@"lat"];
    [messagedict setObject:lngEiffelTower forKey:@"lon"];
    
    NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
    //        [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];
    [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime1] forKey:@"chatTime"];
    
    [dict setObject:messagedict forKey:@"message"];
    [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"] forKey:@"sourceId"];
    [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:dict];
    [socket emit:@"exmessage" with:msgArray];
    
}


#pragma mark - Sticky ExchangeDetail View

-(void) setupExchangeDetaiPage
{
    UIView * exchangeDetailView = [[UIView alloc]init];
    [exchangeDetailView setBackgroundColor:clearcolor];
    [exchangeDetailView setFrame:CGRectMake(0,0,delegate.windowWidth,190)];
    [self.view addSubview:exchangeDetailView];
    
    successBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [successBtn setBackgroundColor:whitecolor];
    [successBtn setTitleColor:NameColor forState:UIControlStateNormal];
    [successBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [successBtn setTitle:[delegate.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
    [successBtn setFrame:CGRectMake(0,0,delegate.windowWidth/2,40)];
    [successBtn addTarget:self action:@selector(successBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    failedBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [failedBtn setBackgroundColor:whitecolor];
    [failedBtn setTitleColor:redcolor forState:UIControlStateNormal];
    [failedBtn.titleLabel setFont:[UIFont fontWithName:appFontBold size:16]];
    [failedBtn setTitle:[delegate.languageDict objectForKey:@"decline"] forState:UIControlStateNormal];
    [failedBtn setFrame:CGRectMake(delegate.windowWidth/2,0,delegate.windowWidth/2,40)];
    [failedBtn addTarget:self action:@selector(failedBtnTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    [exchangeDetailView addSubview:failedBtn];
    if ([[delegate.exchangeDetaiArray objectAtIndex:1]intValue]==0)
    {
        if ([[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"status"]isEqualToString:@"Pending"])
        {
            [failedBtn setTitle:[delegate.languageDict objectForKey:@"decline"] forState:UIControlStateNormal];
            [successBtn setTitle:[delegate.languageDict objectForKey:@"accept"] forState:UIControlStateNormal];
        }
        else
        {
            [failedBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            [successBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
        }
        [exchangeDetailView addSubview:successBtn];
    }
    else
    {
        if ([[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"status"]isEqualToString:@"Pending"])
        {
            [failedBtn setFrame:CGRectMake(0,0,delegate.windowWidth,40)];
            
            [failedBtn setTitle:[delegate.languageDict objectForKey:@"cancel"] forState:UIControlStateNormal];
            [failedBtn setBackgroundColor:whitecolor];
        }
        else
        {
            [failedBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
            [successBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
            [exchangeDetailView addSubview:successBtn];
        }
    }
    /*
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:whitecolor];
    [contentview setFrame:CGRectMake(0,45,delegate.windowWidth,190)];
    
    UIImageView * userImageview = [[[UIImageView alloc]init]autorelease];
    [userImageview setBackgroundColor:[UIColor clearColor]];
    [userImageview setContentMode:UIViewContentModeScaleAspectFill];
    [userImageview sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];//exchanger_image
    userImageview.layer.cornerRadius=20;
    userImageview.layer.masksToBounds=YES;
    [userImageview setFrame:CGRectMake(20,10,40,40)];
    [contentview addSubview:userImageview];
    NSLog(@"exchange detail %@",[delegate.exchangeDetaiArray objectAtIndex:0]);
    UIButton *userBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [userBtn setFrame:CGRectMake(20,10,40,40)];
    [userBtn addTarget:self action:@selector(userPicBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [contentview addSubview:userBtn];
    
    UILabel * usernameLabel = [[[UILabel alloc]init]autorelease];
    [usernameLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
    [usernameLabel setTextColor:headercolor];
    [usernameLabel setNumberOfLines:0];
    [usernameLabel setBackgroundColor:[UIColor clearColor]];
    [usernameLabel setText:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_name"]];
    [usernameLabel setFrame:CGRectMake(70,10,delegate.windowWidth-90,20)];
    [contentview addSubview:usernameLabel];
    
    
    
    UILabel * dateLabel = [[[UILabel alloc]init]autorelease];
    [dateLabel setFont:[UIFont fontWithName:appFontRegular size:10]];
    [dateLabel setTextColor:AppTextColor];
    [dateLabel setNumberOfLines:0];
    [dateLabel setBackgroundColor:[UIColor clearColor]];
    [dateLabel setText:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_time"]];
    [dateLabel setFrame:CGRectMake(70,30,delegate.windowWidth-90,20)];
    [contentview addSubview:dateLabel];
    
    UIView * lineview = [[[UIView alloc] init] autorelease];
    [lineview setBackgroundColor:BackGroundColor];
    [lineview setFrame:CGRectMake(0, 60, delegate.windowWidth, 1)];
    [contentview addSubview:lineview];
    
    UIImageView * exchangeItemImageview = [[[UIImageView alloc]init]autorelease];
    [exchangeItemImageview setBackgroundColor:[UIColor clearColor]];
    [exchangeItemImageview setContentMode:UIViewContentModeScaleAspectFill];
    [exchangeItemImageview sd_setImageWithURL:[NSURL URLWithString:[[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_product"]objectForKey:@"item_image"]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [exchangeItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)-127.5,70,80,80)];
    exchangeItemImageview.layer.cornerRadius=40;
    exchangeItemImageview.layer.masksToBounds=YES;
    [contentview addSubview:exchangeItemImageview];
    
    UIButton *exchangeImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [exchangeImgBtn setFrame:CGRectMake((delegate.windowWidth/2)-127.5,70,80,80)];
    [exchangeImgBtn addTarget:self action:@selector(exchangePicBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [contentview addSubview:exchangeImgBtn];
    
    UIImageView * youItemImageview = [[[UIImageView alloc]init]autorelease];
    [youItemImageview setBackgroundColor:[UIColor clearColor]];
    [youItemImageview setContentMode:UIViewContentModeScaleAspectFill];
    [youItemImageview sd_setImageWithURL:[NSURL URLWithString:[[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"my_product"]objectForKey:@"item_image"]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
    [youItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)+47.5,70,80,80)];
    youItemImageview.layer.cornerRadius=40;
    youItemImageview.layer.masksToBounds=YES;
    [contentview addSubview:youItemImageview];
    
    UIButton * youImgBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [youImgBtn setFrame:CGRectMake((delegate.windowWidth/2)+47.5,70,80,80)];
    [youImgBtn addTarget:self action:@selector(yourPicBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [contentview addSubview:youImgBtn];
    
    UIImageView * exchangeImgView = [[[UIImageView alloc]init]autorelease];
    [exchangeImgView setBackgroundColor:[UIColor clearColor]];
    [exchangeImgView setContentMode:UIViewContentModeScaleAspectFit];
    [exchangeImgView setImage:[UIImage imageNamed:@"exchangeImg.png"]];
    [exchangeImgView  setFrame:CGRectMake((delegate.windowWidth/2)-7.5,98,15,25)];
    exchangeImgView.layer.masksToBounds=YES;
    [contentview addSubview:exchangeImgView];
    
    UILabel * exItemLabel = [[[UILabel alloc]init]autorelease];
    [exItemLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [exItemLabel setTextColor:headercolor];
    [exItemLabel setNumberOfLines:2];
    [exItemLabel setBackgroundColor:whitecolor];
    [exItemLabel setTextAlignment:NSTextAlignmentCenter];
    [exItemLabel setText:[delegate attributestringtostring:[[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_product"]objectForKey:@"item_name"]]];
    [exItemLabel setFrame:CGRectMake((delegate.windowWidth/2)-147.5,155,120,30)];
    [contentview addSubview:exItemLabel];
    
    UILabel * yourItemLabel = [[[UILabel alloc]init]autorelease];
    [yourItemLabel setFont:[UIFont fontWithName:appFontRegular size:12]];
    [yourItemLabel setTextColor:headercolor];
    [yourItemLabel setNumberOfLines:2];
    [yourItemLabel setBackgroundColor:whitecolor];
    [yourItemLabel setTextAlignment:NSTextAlignmentCenter];
    [yourItemLabel setText:[delegate attributestringtostring:[[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"my_product"]objectForKey:@"item_name"]]];
    [yourItemLabel setFrame:CGRectMake((delegate.windowWidth/2)+27.5,155,120,30)];
    [contentview addSubview:yourItemLabel];
    [exchangeDetailView addSubview:contentview];
    
    
    
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [usernameLabel setTextAlignment:NSTextAlignmentRight];
        [dateLabel setTextAlignment:NSTextAlignmentRight];
        [userImageview setFrame:CGRectMake(delegate.windowWidth-60,10,40,40)];
        [usernameLabel setFrame:CGRectMake(20,10,delegate.windowWidth-90,20)];
        [dateLabel setFrame:CGRectMake(20,30,delegate.windowWidth-90,20)];
        [exchangeItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)+47.5,70,80,80)];
        [youItemImageview  setFrame:CGRectMake((delegate.windowWidth/2)-127.5,70,80,80)];
        [exchangeImgView  setFrame:CGRectMake((delegate.windowWidth/2)-7.5,98,15,25)];
        [exItemLabel setFrame:CGRectMake((delegate.windowWidth/2)+27.5,155,120,30)];
        [yourItemLabel setFrame:CGRectMake((delegate.windowWidth/2)-147.5,155,120,30)];
    } */
    
}

-(void) userPicBtnClicked
{
    [messageTextField resignFirstResponder];
    ProfileDetailPage * profilePageObj = [[ProfileDetailPage alloc]init];
    [profilePageObj loadingUserDetails:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_id"] ];
    [self.navigationController pushViewController:profilePageObj animated:NO];
}

-(void) exchangePicBtnClicked
{
    [messageTextField resignFirstResponder];
    
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self productDetaiPageNavigation:[[delegate.exchangeDetaiArray objectAtIndex:0]valueForKeyPath:@"exchange_product.item_id"]];
}
-(void) yourPicBtnClicked
{
    [messageTextField resignFirstResponder];
    [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
    [self productDetaiPageNavigation:[[delegate.exchangeDetaiArray objectAtIndex:0]valueForKeyPath:@"my_product.item_id"]];
}

-(void)productDetaiPageNavigation:(NSString*)itemId
{
    if ([delegate connectedToNetwork] == NO)
    {
        [delegate networkError];
    }else
    {
        self.itemID = itemId;
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@searchbyitem",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&item_id=%@&user_id=%@&lang_type=%@",restAuth,itemId,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[delegate gettingLanguageCode]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSMutableDictionary *defaultDict = [[NSMutableDictionary alloc]init];
                        NSMutableDictionary *temp = [[NSMutableDictionary alloc]init];
                        [temp addEntriesFromDictionary:responseDictionary];
                        [defaultDict addEntriesFromDictionary:[delegate.defensiveClassObj testingHomePageData:temp type:@""]];
                        [itemDetailArray removeAllObjects];
                        [itemDetailArray addObjectsFromArray:[[defaultDict objectForKey:@"result"]objectForKey:@"items"]];
                        [self performSelectorOnMainThread:@selector(pageRedirection) withObject:nil waitUntilDone:YES];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
            }
        }];
        [dataTask resume];
    }
}
#pragma mark  Redirect to itemDetail
-(void) pageRedirection
{
    int tag =0;
    int viewCount =[[[itemDetailArray objectAtIndex:tag]objectForKey:@"views_count"]intValue];
    viewCount = viewCount+1;
    
    if ([NSString stringWithFormat:@"%d",viewCount] != (NSString*)[NSNull null])
    {
        if ([[itemDetailArray objectAtIndex:tag]isKindOfClass:[NSDictionary class]])
        {
            NSMutableDictionary * dict = [[NSMutableDictionary alloc]init];
            [dict addEntriesFromDictionary:[itemDetailArray objectAtIndex:tag]];
            [dict setObject:[NSString stringWithFormat:@"%d",viewCount] forKey:@"views_count"];
            [itemDetailArray replaceObjectAtIndex:tag withObject:dict];
            [dict release];
            
        }
    }
    ItemDetailPage * itemDetailPageObj = [[ItemDetailPage alloc]initWithNibName:@"ItemDetailPage" bundle:nil];
    [itemDetailPageObj detailPageArray:itemDetailArray selectedIndex:tag];
    [self.navigationController pushViewController:itemDetailPageObj animated:YES];
    itemDetailPageObj.product_Id = self.itemID;
    if (![[[itemDetailArray objectAtIndex:tag]objectForKey:@"stream_name"]isEqualToString:@""]){
        itemDetailPageObj.videoPage = @"true";
    }else{
        itemDetailPageObj.videoPage = @"false";
    }
    itemDetailPageObj.refreshInfo = ^(BOOL shouldRefresh) {
        if (shouldRefresh) {
            // Code to refresh information
            NSLog(@"Refreshing information");
        } else {
            NSLog(@"Not refreshing information");
        }
    };
    [itemDetailPageObj release];
    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
    
}
#pragma mark - Accept and Cancel Exchange

-(void) failedBtnTapped:(id) sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        
        [messageTextField resignFirstResponder];
        
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            exchangeBtnType = 1;
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@exchangestatus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate ;
            if ([[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"status"]isEqualToString:@"Pending"])
            {
                if ([[delegate.exchangeDetaiArray objectAtIndex:1]intValue]==0)
                {
                    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=decline",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
                }
                else
                {
                    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=cancel",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
                }
            }
            else
            {
                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=failed",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
                
            }
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSError *parseError = nil;
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Exchange_updated_successfully"] tag:0 subject:[delegate.languageDict objectForKey:@"success"]];
                            [delegate.exchangeDetaiArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%d",exchangeBtnType]];
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                        else
                        {
                            //Status Already Updated
                            if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Status Already Updated"]){
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"Status Already Updated"] tag:5 subject:[delegate.languageDict objectForKey:@"success"]];
                            }else{
                                [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:1 subject:[delegate.languageDict objectForKey:@"success"]];
                                
                            }
                        }
                    });
                }
            }];
            [dataTask resume];
            
        }
    });
}

-(void) successBtnTapped:(id) sender
{
    dispatch_async(dispatch_get_main_queue(), ^{
        
        [self performSelectorOnMainThread:@selector(startLoadig) withObject:nil waitUntilDone:YES];
        
        if ([delegate connectedToNetwork] == NO)
        {
            [delegate networkError];
        }else{
            
            NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
            NSString *urlString = [NSString stringWithFormat:@"%@exchangestatus",restSiteURL];
            NSURL *url = [NSURL URLWithString:urlString];
            NSString *userUpdate = nil ;
            if ([[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"status"]isEqualToString:@"Pending"])
            {
                if ([[delegate.exchangeDetaiArray objectAtIndex:1]intValue]==0)
                {
                    exchangeBtnType = 3;
                    userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=accept",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
                }
            }
            else
            {
                exchangeBtnType = 2;
                userUpdate = [NSString stringWithFormat:@"%@&user_id=%@&exchange_id=%@&status=success",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
                
            }
            
            //create the Method "GET" or "POST"
            [urlRequest setHTTPMethod:@"POST"];
            [urlRequest setURL:url];
            //Convert the String to Data
            NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
            
            //Apply the data to the body
            [urlRequest setHTTPBody:data1];
            
            NSURLSession *session = [NSURLSession sharedSession];
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
                if(data!=nil){
                    dispatch_async(dispatch_get_main_queue(), ^{
                        NSError *parseError = nil;
                        NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                        if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                        {
                            [self showAlertconroll:[delegate.languageDict objectForKey:@"Exchange_updated_successfully"] tag:0 subject:[delegate.languageDict objectForKey:@"success"]];
                            [delegate.exchangeDetaiArray replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%d",exchangeBtnType]];
                        }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                            [HSUtility adminDisable];
                        }
                        else
                        {
                            //Status Already Updated
                            if([[responseDictionary objectForKey:@"message"] isEqualToString:@"Status Already Updated"]){
                                [self showAlertconroll:[delegate.languageDict objectForKey:@"Status Already Updated"] tag:5 subject:[delegate.languageDict objectForKey:@"success"]];
                            }else{
                                [self showAlertconroll:[responseDictionary objectForKey:@"message"] tag:1 subject:[delegate.languageDict objectForKey:@"success"]];
                                
                            }
                        }
                    });
                }
            }];
            [dataTask resume];
        }
    });
}

#pragma mark - Chat History Parsing

-(void) getMessageDetails
{
    [getChatMessageArray removeAllObjects];
    
    
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@&type=exchange&source_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_id"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            dispatch_async(dispatch_get_main_queue(), ^{
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [getChatMessageArray removeAllObjects];
                    [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
//                    [messageButton setEnabled:YES];
                    [chatTableView reloadData];
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }else{
                [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
            }
            });
        }
    }];
    [dataTask resume];
}

-(void) getChatId
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchatid",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            dispatch_async(dispatch_get_main_queue(), ^{
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                [chatIDValue removeAllObjects];
                [chatIDValue addObject:[responseDictionary objectForKey:@"chat_id"]];
                
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            });
        }
    }];
    [dataTask resume];
}

-(void) getChatMessage:(NSMutableArray*)chatMessageArray index:(int)index;
{
    NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
    NSString *urlString = [NSString stringWithFormat:@"%@getchat",restSiteURL];
    NSURL *url = [NSURL URLWithString:urlString];
    NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&receiver_id=%@type=exchange&source_id=%@&offset=0&limit=20",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_id"],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
    
    //create the Method "GET" or "POST"
    [urlRequest setHTTPMethod:@"POST"];
    [urlRequest setURL:url];
    //Convert the String to Data
    NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
    
    //Apply the data to the body
    [urlRequest setHTTPBody:data1];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        if(data!=nil){
            dispatch_async(dispatch_get_main_queue(), ^{
            NSError *parseError = nil;
            NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
            if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
            {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [getChatMessageArray removeAllObjects];
                    [getChatMessageArray addObjectsFromArray:[[[[[responseDictionary objectForKey:@"chats"]objectForKey:@"chats"] reverseObjectEnumerator] allObjects] mutableCopy]];
                    [self performSelectorOnMainThread:@selector(chatDetailReload) withObject:nil waitUntilDone:YES];
                });
                
            }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                [HSUtility adminDisable];
            }
            });
        }
    }];
    [dataTask resume];}


#pragma  mark - send and receive data appened

-(void) appendingData:(NSMutableDictionary*) response
{
    NSString * receiverString =[response objectForKey:@"sender"];
    NSString * senderString =[response objectForKey:@"receiver"];
    NSString * chattimeStr = @"";
    /*NSArray * datedataArray = [[[response objectForKey:@"message"]objectForKey:@"chatTime"]componentsSeparatedByString:@" "];
     if ([datedataArray count]==3)
     {
     chattimeStr = [NSString stringWithFormat:@"%d-%@-%@",(int)[[datedataArray objectAtIndex:1]intValue],[datedataArray objectAtIndex:0],[datedataArray objectAtIndex:2]];
     }
     else
     {
     chattimeStr = [[response objectForKey:@"message"]objectForKey:@"chatTime"];
     }*/
    chattimeStr = [[response objectForKey:@"message"]objectForKey:@"chatTime"];
    
    NSMutableDictionary * messageDict = [[NSMutableDictionary alloc]init];
    [messageDict addEntriesFromDictionary:[response objectForKey:@"message"]];
    [messageDict setObject:chattimeStr forKey:@"chatTime"];
    
    [response setObject:receiverString forKey:@"receiver"];
    [response setObject:senderString forKey:@"sender"];
    [response setObject:@"normal" forKey:@"type"];
    
    [response setObject:messageDict forKey:@"message"];
    [getChatMessageArray addObject:response ];
    [chatTableView reloadData];
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
}


//- (void) socketIO:(SocketIO *)socket didReceiveEvent:(SocketIOPacket *)packet
//{
//    NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
//    if ([[[packet.data JSONValue]objectForKey:@"args"]count]!=0)
//    {
//        [response addEntriesFromDictionary:[[[packet.data JSONValue]objectForKey:@"args"]objectAtIndex:0]];
//
//        //If chater send text, it updated in our view
//        if([response objectForKey:@"receiver"]!=NULL){
//            if([[response objectForKey:@"receiver"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]] && [[response objectForKey:@"sourceId"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"normal"])
//            {
//                [self appendingData:response];
//            }
//            else if ([[response objectForKey:@"receiver"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]] && [[response objectForKey:@"sourceId"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"image"])
//            {
//                NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
//                [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
//                [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
//                [messagedetaildict setObject:[[response objectForKey:@"message"]objectForKey:@"view_url"] forKey:@"upload_image"];
//
//                time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
//                [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
//                NSMutableDictionary *dict = [NSMutableDictionary new];
//                [dict setObject:messagedetaildict forKey:@"message"];
//                [dict setObject:@"image" forKey:@"type"];
//
//                [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
//                [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
//                [getChatMessageArray addObject:dict];
//                [chatTableView reloadData];
//                if ([getChatMessageArray count]>0)
//                {
//                    NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
//                    [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
//                }
//            }
//            else if ([[response objectForKey:@"receiver"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]] && [[response objectForKey:@"sourceId"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"share_location"])
//            {
//                NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
//                [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
//                [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
//                [messagedetaildict setObject:[[response objectForKey:@"message"]valueForKey:@"chatTime"] forKey:@"chatTime"];
//
//                NSString *latEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lat"];
//
//                NSString *lngEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lon"];
//                [messagedetaildict setObject:latEiffelTower forKey:@"latitude"];
//                [messagedetaildict setObject:lngEiffelTower forKey:@"longitude"];
//
//                NSMutableDictionary *dict = [NSMutableDictionary new];
//                [dict setObject:messagedetaildict forKey:@"message"];
//                [dict setObject:@"share_location" forKey:@"type"];
//                [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
//                [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
//                [getChatMessageArray addObject:dict];
//                [chatTableView reloadData];
//                if ([getChatMessageArray count]>0)
//                {
//                    NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
//                    [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
//                }
//
//            }
//
//        }else{
//            //If chater typing, Show typing.....
//            if ([[response objectForKey:@"message"]isKindOfClass:[NSString class]])
//            {
//                if([[response objectForKey:@"receiverId"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]] && [[response objectForKey:@"sourceId"] isEqualToString:[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]] ){
//                    if ([[response objectForKey:@"message"]isEqualToString:@"type"])
//                    {
//                        [typingView setHidden:NO];
//                    }
//                    else
//                    {
//                        [typingView setHidden:YES];
//                    }
//                }
//            }
//        }
//    }
//    SocketIOCallback cb = ^(id argsData) {
//        NSDictionary *response = argsData;
//        NSLog(@"ack arrived: %@ %@", response,cb);
//    };
//}
//
//# pragma mark - socket.IO-objc delegate methods
//
//- (void) socketIODidConnect:(SocketIO *)socket
//{
//    NSLog(@"socket.io connected.");
//}
//
//- (void) reconnect {
//    socketIO.useSecure = YES;
//    [socketIO connectToHost:chatURL onPort:8086];
//
//}
//
//- (void) socketIO:(SocketIO *)socket onError:(NSError *)error
//{
////    if ([error code] == SocketIOUnauthorized) {
//        NSLog(@"not authorized");
////    } else {
//        NSLog(@"onError() %@", error);
////    }
//}
//
//- (void) socketIODidDisconnect:(SocketIO *)socket disconnectedWithError:(NSError *)error
//{
//    NSLog(@"socket.io disconnected. did error occur? %@", error);
//}

#pragma mark  Check now text is typing stage using Timer

-(void)checkTheTextTyping:(NSTimer*)timer
{
    if ([[previousString objectAtIndex:0] length]!=0)
    {
        if ([[previousString objectAtIndex:0] length]==messageTextField.text.length)
        {
            NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
            [messagedict setObject:@"untype" forKey:@"message"];
            [messagedict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
            [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
            [messagedict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"] forKey:@"sourceId"];
            NSMutableArray *msgArray = [[NSMutableArray alloc]init];
            [msgArray addObject:messagedict];
            [socket emit:@"exmessageTyping" with:msgArray];
            
            if ([textFieldTimer isValid]) {
                [textFieldTimer invalidate];
            }
            textFieldTimer = nil;
        }
    }
    [previousString replaceObjectAtIndex:0 withObject:messageTextField.text];
}

#pragma mark - TableViewDelagate

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    @try{
        
        NSString * itemtitle;
        if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
        {
            itemtitle=@"";
        }else{
            itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
        }
        CGSize messageSize = [PTSMessagingCell messageSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
        if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"about"]){
            CGSize titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"about"],[delegate attributestringtostring:itemtitle]]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate attributestringtostring:itemtitle],[delegate.languageDict objectForKey:@"about"]]];
            }
            CGSize typMsgSize = [PTSMessagingCell typeMsgSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
            if(typMsgSize.height+15+10>80){
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+50;
            }else{
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+120;
            }
            
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"offer"]){
            CGSize titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"send_offer_req"],[delegate attributestringtostring:itemtitle]]];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                titleSize = [PTSMessagingCell tilteSize:[NSString stringWithFormat:@"%@ %@",[delegate attributestringtostring:itemtitle],[delegate.languageDict objectForKey:@"Sendofferrequeston"]]];
            }
            CGSize typMsgSize = [PTSMessagingCell typeMsgSize:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"]];
            if(typMsgSize.height+15+30>80){
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+typMsgSize.height+15+70;
            }else{
                return titleSize.height + (2*[PTSMessagingCell textMarginVertical])+120;
            }
        }
        else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"] || [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"]){
            
            return 220;
        }else{
            if (indexPath.row!=0)
            {
                
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                
                NSTimeInterval pepoch = [[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * pdate = [NSDate dateWithTimeIntervalSince1970:pepoch];
                if (![[dateFormatter stringFromDate:pdate] isEqualToString:[dateFormatter stringFromDate:date]])
                    
                    //                if (![[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"]isEqualToString:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"]])
                {
                    return 60+messageSize.height + 2*[PTSMessagingCell textMarginVertical];
                }
                else
                {
                    return 40+ messageSize.height + 2*[PTSMessagingCell textMarginVertical];
                }
            }
            else
            {
                return 60+messageSize.height + 2*[PTSMessagingCell textMarginVertical];
            }
        }
    }
    @catch(NSException *E){
        NSLog(@"exception in MessageDetail height");
    }
}

-(void)configureCell:(id)cell atIndexPath:(NSIndexPath *)indexPath {
    PTSMessagingCell* ccell = (PTSMessagingCell*)cell;
    @try
    {
        
        [ccell.imageLoader setHidden:YES];
        [ccell.imageLoader setTag:99];
        [ccell.loadBG setHidden:YES];
        
        //check username and sender are equal
        if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"normal"]){
            ccell.type=@"message";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            if([delegate.languageSelected isEqualToString:@"Arabic"])
                [ccell.messageLabel setTextAlignment:NSTextAlignmentRight];
        }
        else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"about"])
        {
            ccell.type=@"about";
            NSString * itemtitle;
            if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
            {
                itemtitle=@"";
            }else{
                itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
            }
            NSString * title=[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"about"],itemtitle];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                title=[NSString stringWithFormat:@"%@ %@",itemtitle,[delegate.languageDict objectForKey:@"about"]];
                
            }
            
            NSMutableAttributedString * string = [[NSMutableAttributedString alloc] initWithString:title];
            NSRange range = [title rangeOfString:itemtitle];
            [string addAttribute:NSForegroundColorAttributeName value:AppThemeColor range:range];
            ccell.titleLabel.attributedText = string;
            [ccell.avatarImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"offer"]){
            ccell.type=@"offer";
            NSString * itemtitle;
            if ([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"] isEqual:[NSNull null]])
            {
                itemtitle=@"";
            }else{
                itemtitle=[delegate attributestringtostring:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_title"]];
            }
            NSString * title=[NSString stringWithFormat:@"%@ %@",[delegate.languageDict objectForKey:@"send_offer_req"],itemtitle];
            if([delegate.languageSelected isEqualToString:@"Arabic"]){
                title=[NSString stringWithFormat:@"%@ %@",itemtitle,[delegate.languageDict objectForKey:@"Sendofferrequeston"]];
            }
            NSMutableAttributedString * string = [[NSMutableAttributedString alloc] initWithString:title];
            NSRange range = [title rangeOfString:itemtitle];
            [string addAttribute:NSForegroundColorAttributeName value:AppThemeColor range:range];
            ccell.titleLabel.attributedText = string;
            [ccell.avatarImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"item_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            [ccell.priceLabel setText:[NSString stringWithFormat:@"%@",[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"offer_price"]]];
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"]){
            ccell.type=@"image";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            if ([[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]isKindOfClass:[UIImage class]])
            {
                [ccell.ChatImageView setImage:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]];
                [ccell.imageLoader setHidden:NO];
                [ccell.imageLoader startAnimation];
                [ccell.loadBG setHidden:NO];
            }
            else
            {
                [ccell.ChatImageView sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@",[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]]]placeholderImage:[UIImage imageNamed:@"defaultuser"]];
            }
            [ccell.ChatImageView setContentMode:UIViewContentModeScaleAspectFill];
            [ccell.ChatImageView setClipsToBounds:YES];
        }else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"]){
            ccell.type=@"share_location";
            if ([[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"]isEqualToString:[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"sender"]])
            {
                ccell.sent = YES;
            } else {
                ccell.sent = NO;
            }
            
            NSString *latEiffelTower = [NSString stringWithFormat:@"%f",[[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"]floatValue]];
            
            NSString *lngEiffelTower = [NSString stringWithFormat:@"%f",[[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]floatValue]];
            
//            NSString *staticMapUrl = [NSString stringWithFormat:@"https://maps.google.com/maps/api/staticmap?markers=color:red|%@,%@&zoom=15&size=500x300&sensor=true&key=%@",latEiffelTower,lngEiffelTower,GOOGLE_API_KEY];
            
            NSString *staticMapUrl = [NSString stringWithFormat:@"https://maps.google.com/maps/api/staticmap?markers=color:red|%@,%@&zoom=15&size=500x300&sensor=true&key=%@",latEiffelTower,lngEiffelTower,delegate.googlemapkey];

            ccell.ChatImageView.contentMode = UIViewContentModeScaleAspectFill;
            NSURL *mapUrl = [NSURL URLWithString:[staticMapUrl stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLFragmentAllowedCharacterSet]]];

            [ccell.ChatImageView sd_setImageWithURL:mapUrl placeholderImage:[UIImage imageNamed:@"defaultuser"]];
        }
        
        
        ccell.cellwindowWidth = delegate.windowWidth;
        [ccell.timeLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
        [ccell.timeLabel setTextColor:CommentDaysTextColor];
        [ccell.messageLabel setFont:[UIFont fontWithName:appFontRegular size:17]];
        [ccell.titleLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
        [ccell.priceLabel setFont:[UIFont fontWithName:appFontRegular size:13]];
        ccell.messageLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"message"];
        
        NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
        NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
        NSDateFormatter* df = [[NSDateFormatter alloc] init];
        [df setLocale:[[NSLocale alloc] initWithLocaleIdentifier:@"en_US"]];
        [df setTimeZone:[NSTimeZone systemTimeZone]];
        [df setDateFormat:@"yyyy-mm-dd hh:mm:ss"];
        
        NSDate* newDate = [df dateFromString:[df stringFromDate:[NSDate date]]];
        [df setDateFormat:@"hh:mm a"];
//        newDate = [df stringFromDate:date];
        
        ccell.messagetimeLabel.text= [NSString stringWithFormat:@"%@", [df stringFromDate:date]];
        
        NSLog(@"dateString %@",newDate);
        
        NSString * deviceLanguage = [[NSLocale preferredLanguages] objectAtIndex:0];
        NSDateFormatter * dateFormatterww = [NSDateFormatter new];
        NSLocale * locale = [[NSLocale alloc] initWithLocaleIdentifier:deviceLanguage];
        
        [dateFormatterww setDateFormat:@"dd MMMM, EEEE"];
        [dateFormatterww setLocale:locale];
        
        NSString * dateString = [dateFormatterww stringFromDate:[NSDate date]];
        
        NSLog(@"dateString:%@", dateString);
        
        
        if (indexPath.row!=0)
        {
            NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
            
            NSTimeInterval pepoch = [[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * pdate = [NSDate dateWithTimeIntervalSince1970:pepoch];
            if (![[dateFormatter stringFromDate:pdate] isEqualToString:[dateFormatter stringFromDate:date]])
                
                //            if (![[[[getChatMessageArray objectAtIndex:indexPath.row-1]objectForKey:@"message"]objectForKey:@"chatTime"]isEqualToString:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"]])
            {
                ccell.showTime = YES;
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                NSLog(@"dateFormatter%@",[self changeMonth:[dateFormatter stringFromDate:date]]);
                
                ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
                
                
                //                NSDateFormatter *timeFormatter = [[NSDateFormatter alloc]init];
                //                timeFormatter.dateFormat = @"HH:mm";
                //
                //                NSLocale *twelveHourLocale = [[NSLocale alloc] initWithLocaleIdentifier:@"en_US_POSIX"];
                //                timeFormatter.locale = twelveHourLocale;
                //
                //                NSString *dateString = [timeFormatter stringFromDate: date];
                //
                
                
                
                //                UIView *firstview;
                //                firstview.frame = CGRectMake((delegate.windowWidth/2), 3, (delegate.windowWidth/2)-10, 5);
                //                firstview.backgroundColor= [UIColor greenColor];
                //
                //                [ccell.timeLabel addSubview:firstview];
                //                ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
                [ccell.timeLabel setHidden:NO];
            }
            else
            {
                NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
                NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
                ccell.timeLabel.text = [dateFormatter stringFromDate:date];
                ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
                
                ccell.showTime = NO;
                //                UIView *firstview;
                //                firstview.frame = CGRectMake((delegate.windowWidth/2), 3, (delegate.windowWidth/2)-10, 5);
                //                firstview.backgroundColor= [UIColor greenColor];
                //
                //                [ccell.timeLabel addSubview:firstview];
                //                ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
                [ccell.timeLabel setHidden:YES];
            }
        }
        else
        {
            NSTimeInterval epoch = [[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"] doubleValue];
            NSDate * date = [NSDate dateWithTimeIntervalSince1970:epoch];
            ccell.timeLabel.text = [self changeMonth:[dateFormatter stringFromDate:date]];
            
            NSLog(@"dateFormatter%@",[self changeMonth:[dateFormatter stringFromDate:date]]);
            
            ccell.showTime = YES;
            //            ccell.timeLabel.text = [[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"chatTime"];
            [ccell.timeLabel setHidden:NO];
        }
        [ccell setBackgroundColor:BackGroundColor];
    }
    @catch(NSException *e){
        NSLog(@"Exception in Cell updation");
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [getChatMessageArray count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* cellIdentifier = @"messagingCell";
    PTSMessagingCell * cell = (PTSMessagingCell*) [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[PTSMessagingCell alloc] initMessagingCellWithReuseIdentifier:cellIdentifier];
    }
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    [self configureCell:cell atIndexPath:indexPath];
    [cell setBackgroundColor:[UIColor clearColor]];
    return cell;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}




#pragma mark - Reload ChatHistory Table

-(void) chatDetailReload
{
    [chatTableView reloadData];
}


#pragma mark - TextFieldDelegate

-(BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    return YES;
}

- (void)textViewDidBeginEditing:(UITextView *)textView
{
    if (textView.textColor==[UIColor lightGrayColor])
    {
        textView.text = @"";
        textView.textColor = headercolor;
    }
    [textView becomeFirstResponder];
}

- (void)textViewDidEndEditing:(UITextView *)textView
{
    if ([textView.text isEqualToString:@""]) {
        textView.text = [delegate.languageDict objectForKey:@"writemessage"];
        textView.textColor = [UIColor lightGrayColor]; //optional
    }
    [textView resignFirstResponder];
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    if([textView.text length]<500){
        if([textView.text length]>0){
            NSString *lastChar = [textView.text substringFromIndex:[textView.text length] - 1];
            if([lastChar isEqualToString:@" "]){
                if([text isEqualToString:lastChar]){
                    return NO;
                }
            }
        }
        const char * _char = [text cStringUsingEncoding:NSUTF8StringEncoding];
        int isBackSpace = strcmp(_char, "\b");
        if( ![text isEqualToString:[text stringByTrimmingCharactersInSet:[NSCharacterSet newlineCharacterSet]]] ) {
            [textView resignFirstResponder];
            return NO;
        }
        else  if (isBackSpace == -8)
        {
            return YES;
        }
        else if([[textView text] length] > exmessageMAX_LENGTH)
        {
            return NO;
        }
        
    }else{
        return NO;
    }
    return YES;
}

-(BOOL)textViewShouldEndEditing:(UITextView *)textView
{
    return YES;
}

- (void)textViewDidChange:(UITextView *)textView
{
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    [messagedict setObject:@"type" forKey:@"message"];
    [messagedict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    [messagedict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"] forKey:@"sourceId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:messagedict];
    [socket emit:@"exmessageTyping" with:msgArray];
    
    if (!textFieldTimer)
    {
        textFieldTimer = [NSTimer scheduledTimerWithTimeInterval:1.0f
                                                          target:self
                                                        selector:@selector(checkTheTextTyping:)
                                                        userInfo:nil
                                                         repeats:YES];
    }
}
#pragma mark  FrameChanges

-(void)keyboardFrameDidChange:(NSNotification*)notification{
    NSDictionary* info = [notification userInfo];
    kKeyBoardFrame = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue];
    [UIView beginAnimations:nil context:NULL];
    [UIView setAnimationBeginsFromCurrentState:YES];
    [UIView setAnimationDuration:0.3];
    
    
    if (delegate.windowHeight!=kKeyBoardFrame.origin.y)
    {
        if (is_iPhoneX) {
            if (kKeyBoardFrame.origin.y <800){
                [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-150,delegate.windowWidth, 50)];
            }else{
                [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-160,delegate.windowWidth, 50)];
            }
            [typingView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-175,delegate.windowWidth,25)];

            [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-200-kKeyBoardFrame.size.height)];
        }else{
            
            [messageView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-126,delegate.windowWidth, 50)];
            [typingView setFrame:CGRectMake(0,kKeyBoardFrame.origin.y-151,delegate.windowWidth,25)];
            [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-173-kKeyBoardFrame.size.height)];
        }
    }
    else
    {
        if (is_iPhoneX) {
            [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-200)];
            [typingView setFrame:CGRectMake(0,delegate.windowHeight-175,delegate.windowWidth,25)];
            [messageView setFrame:CGRectMake(0,delegate.windowHeight-160,delegate.windowWidth, 50)];
        }else{
            [chatTableView setFrame:CGRectMake(0, 50, delegate.windowWidth, delegate.windowHeight-173)];
            [typingView setFrame:CGRectMake(0,delegate.windowHeight-151,delegate.windowWidth,25)];
            [messageView setFrame:CGRectMake(0,delegate.windowHeight-126, delegate.windowWidth, 50)];
        }
    }
    if ([getChatMessageArray count]>0)
    {
        NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
        [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
    }
    [UIView commitAnimations];
}



#pragma mark - Post Message

- (IBAction)messageBtnTapped:(id)sender
{
    NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
    NSMutableDictionary *messagedict = [NSMutableDictionary dictionary];
    [messagedict setObject:@"untype" forKey:@"message"];
    [messagedict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
    [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
    NSMutableArray *msgArray = [[NSMutableArray alloc]init];
    [msgArray addObject:messagedict];
    [socket emit:@"exmessageTyping" with:msgArray];
    if (messageTextField.text.length!=0&&messageTextField.textColor!=[UIColor lightGrayColor])
    {
//        [messageButton setEnabled:NO];
        NSMutableDictionary *messagedict = [[NSMutableDictionary alloc]init];
        time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
        
        [messagedict setObject:messageTextField.text forKey:@"message"];
        [messagedict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
        [messagedict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
        [messagedict setObject:@"normal" forKey:@"type"];
        [messagedict setObject:@"" forKey:@"view_url"];
        [messagedict setObject:@"1" forKey:@"messageContent"];
        [messagedict setObject:@"" forKey:@"lat"];
        [messagedict setObject:@"" forKey:@"lon"];
        
        
        //        [messagedict setObject:[dateFormatter stringFromDate:currentDate] forKey:@"chatTime"];
        [messagedict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
        
        [dict setObject:messagedict forKey:@"message"];
        [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"] forKey:@"sourceId"];
        [dict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"receiverId"];
        [dict setObject:[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchanger_username"] forKey:@"senderId"];
        NSMutableArray *msgArray = [[NSMutableArray alloc]init];
        [msgArray addObject:dict];
        [socket emit:@"exmessage" with:msgArray];
        
        

        NSString * receiverString =[dict objectForKey:@"senderId"];
        NSString * senderString =[dict objectForKey:@"receiverId"];
        NSString * chattimeStr = @"";
   
        chattimeStr = [[dict objectForKey:@"message"]objectForKey:@"chatTime"];
        
        NSMutableDictionary * messageLocalDict = [[NSMutableDictionary alloc]init];
        [messageLocalDict addEntriesFromDictionary:[dict objectForKey:@"message"]];
        [messageLocalDict setObject:chattimeStr forKey:@"chatTime"];
        
        [dict setObject:receiverString forKey:@"receiver"];
        [dict setObject:senderString forKey:@"sender"];
        [dict setObject:@"normal" forKey:@"type"];
        
        [dict setObject:messageLocalDict forKey:@"message"];
        [getChatMessageArray addObject:dict ];
        [chatTableView reloadData];
        if ([getChatMessageArray count]>0)
        {
            NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
            [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
        }
        
        
        
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@sendchat",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&sender_id=%@&chat_id=%@&type=normal&message=%@&created_date=%@&source_id=%@&current_latitude=&current_longitude=&image_url=&chat_type=exchange",restAuth,[[NSUserDefaults standardUserDefaults]objectForKey:@"USERID"],[chatIDValue objectAtIndex:0],messageTextField.text,[NSString stringWithFormat:@"%ld",unixTime],[[delegate.exchangeDetaiArray objectAtIndex:0]objectForKey:@"exchange_id"]];
        messageTextField.text = @"";
        
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                dispatch_async(dispatch_get_main_queue(), ^{
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                if ([[responseDictionary objectForKey:@"status"]isEqualToString:@"true"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        
//                        [self performSelectorOnMainThread:@selector(getMessageDetails) withObject:nil waitUntilDone:YES];
                    });
                    
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }
                });
            }
        }];
        [dataTask resume];
        
        
    }
    else
    {
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[delegate.languageDict objectForKey:@"Please enter some message"] preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                              style: UIAlertActionStyleDestructive
                                                            handler: ^(UIAlertAction *action) {
                                                            }];
        [controller addAction: alertAction];
        [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
    }
}


#pragma mark - Alert Customization

-(void) showAlertconroll:(NSString*)message tag:(int)tag subject:(NSString*)subject
{
    

    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];

    UIAlertController *controller = [UIAlertController alertControllerWithTitle: subject message: message
                                                                 preferredStyle: UIAlertControllerStyleAlert];
    UIAlertAction *alertAction = [UIAlertAction actionWithTitle: @"Ok"
                                                          style: UIAlertActionStyleDestructive
                                                        handler: ^(UIAlertAction *action) {
                                                            if (tag==0)
                                                            {
                                                                if (exchangeBtnType==3)
                                                                {
                                                                    [failedBtn setTitle:[delegate.languageDict objectForKey:@"failed"] forState:UIControlStateNormal];
                                                                    [successBtn setTitle:[delegate.languageDict objectForKey:@"success"] forState:UIControlStateNormal];
                                                                    
                                                                    NSMutableDictionary *tempDict = [[NSMutableDictionary alloc]init];
                                                                    [tempDict addEntriesFromDictionary:[delegate.exchangeDetaiArray objectAtIndex:0]];
                                                                    
                                                                    [tempDict setObject:@"Accepted" forKey:@"status"];
                                                                    [delegate.exchangeDetaiArray replaceObjectAtIndex:0 withObject:tempDict];
                                                                }
                                                                else
                                                                {
                                                                    
                                                                    delegate.currentChater = @"";
                                                                    [self.navigationController popViewControllerAnimated:NO];
                                                                }
                                                            }else if(tag == 5){
                                                                delegate.currentChater = @"";
                                                                [self.navigationController popViewControllerAnimated:NO];
                                                            }
//                                                            if ([statusBar respondsToSelector:@selector(setBackgroundColor:)]) {
//                                                                statusBar.backgroundColor = AppThemeColor;
//                                                            }
                                                        }];
    [controller addAction: alertAction];
    [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
}
-(NSString *) changeMonth : (NSString *) date
{
    NSString * replacemnth=@"";
    replacemnth=[date stringByReplacingOccurrencesOfString:[date substringToIndex:3] withString:[delegate.languageDict objectForKey:[date substringToIndex:3]]];
    return replacemnth;
}



#pragma mark  TableViewDataSource
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSLog(@"exchange msg %@",[getChatMessageArray objectAtIndex:indexPath.row]);
    if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"share_location"]){
        
        UIAlertController * alert = [UIAlertController
                                     alertControllerWithTitle:[delegate.languageDict valueForKey:@"alert"]
                                     message:[delegate.languageDict valueForKey:@"location_view_alert"]
                                     preferredStyle:UIAlertControllerStyleAlert];
        
        UIAlertAction* yesButton = [UIAlertAction
                                    actionWithTitle:[delegate.languageDict valueForKey:@"yes"]
                                    style:UIAlertActionStyleDefault
                                    handler:^(UIAlertAction * action) {
                                        if ([[UIApplication sharedApplication] canOpenURL: [NSURL URLWithString:@"comgooglemaps:"]]) {
                                            NSString *urlString = [NSString stringWithFormat:@"http://maps.google.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:urlString] options:@{} completionHandler:nil];

                                        } else {
                                            NSString *string = [NSString stringWithFormat:@"http://maps.google.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:string] options:@{} completionHandler:nil];

                                            
                                        }
                                    }];
        
        UIAlertAction* noButton = [UIAlertAction
                                   actionWithTitle:[delegate.languageDict valueForKey:@"no"]
                                   style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction * action) {
                                       
                                       NSString* directionsURL = [NSString stringWithFormat:@"http://maps.apple.com/?saddr=%f,%f&daddr=%@,%@&directionsmode=driving",delegate.defaultlatitude,delegate.defaultlongitude,[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"latitude"],[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"longitude"]];
                                       
                                       if ([[UIApplication sharedApplication] respondsToSelector:@selector(openURL:options:completionHandler:)]) {
                                           [[UIApplication sharedApplication] openURL:[NSURL URLWithString: directionsURL] options:@{} completionHandler:^(BOOL success) {}];
                                       } else {
                                           [[UIApplication sharedApplication] openURL:[NSURL URLWithString: directionsURL] options:@{} completionHandler:nil];

                                       }
                                   }
                                   ];
        
        [alert addAction:yesButton];
        [alert addAction:noButton];
        [self presentViewController:alert animated:YES completion:nil];
        
        
        
        
    }
    else if([[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"type"] isEqualToString:@"image"]&&![[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]isKindOfClass:[UIImage class]])
    {
        
        NSMutableArray * array = [NSMutableArray new];
        [array addObject:[[[getChatMessageArray objectAtIndex:indexPath.row]objectForKey:@"message"]objectForKey:@"upload_image"]];
        
        NSMutableArray *photosarray = [NSMutableArray new];
        [photosarray addObjectsFromArray:[IDMPhoto photosWithURLs:array]];
        
        IDMPhotoBrowser *browser = [[IDMPhotoBrowser alloc] initWithPhotos:photosarray];
        browser.delegate = self;
        browser.displayCounterLabel = YES;
        browser.displayActionButton = NO;
        browser.displayDoneButton = YES;
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateNormal];
    //    [browser.doneButton setTitle:[delegate.languageDict objectForKey:@"Done"] forState:UIControlStateSelected];
        [self.view.window.rootViewController presentViewController:browser animated:YES completion:nil];
    }
    
}
-(void)receiveTypingEvent:(NSArray*)dataArray
{
    NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
    [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
    NSString * sourceid = [NSString stringWithFormat:@"%@",[response objectForKey:@"sourceId"]];
    NSString * receiver = [NSString stringWithFormat:@"%@",[response objectForKey:@"receiver"]];
    NSString * exchanger_username = [NSString stringWithFormat:@"%@",[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]];
    NSString * exchange_id = [NSString stringWithFormat:@"%@",[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]];
    
    
    if([receiver isEqualToString:exchanger_username] && [sourceid isEqualToString:exchange_id])
    {
        if ([[response objectForKey:@"message"]isEqualToString:@"type"])
        {
            [typingView setHidden:NO];
        }
        else
        {
            [typingView setHidden:YES];
        }
    }
}
-(void)receiveMessageEvent:(NSArray*)dataArray
{
    NSMutableDictionary *response = [[NSMutableDictionary alloc]init];
    [response addEntriesFromDictionary:[dataArray objectAtIndex:0]];
    if([response objectForKey:@"receiver"]!=NULL){
        
        NSString * sourceid = [NSString stringWithFormat:@"%@",[response objectForKey:@"sourceId"]];
        NSString * receiver = [NSString stringWithFormat:@"%@",[response objectForKey:@"receiver"]];
        NSString * exchanger_username = [NSString stringWithFormat:@"%@",[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchanger_username"]];
        NSString * exchange_id = [NSString stringWithFormat:@"%@",[[delegate.exchangeDetaiArray objectAtIndex:0] objectForKey:@"exchange_id"]];
        
        
        if([receiver isEqualToString:exchanger_username] && [sourceid isEqualToString:exchange_id]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"normal"])
        {
            [self appendingData:response];
        }
        else if ([receiver isEqualToString:exchanger_username] && [sourceid isEqualToString:exchange_id]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"image"])
        {
            NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
            [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
            [messagedetaildict setObject:[[response objectForKey:@"message"]objectForKey:@"view_url"] forKey:@"upload_image"];
            
            time_t unixTime = (time_t) [[NSDate date] timeIntervalSince1970];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%ld",unixTime] forKey:@"chatTime"];
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict setObject:messagedetaildict forKey:@"message"];
            [dict setObject:@"image" forKey:@"type"];
            
            [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
            [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
            [getChatMessageArray addObject:dict];
            [chatTableView reloadData];
            if ([getChatMessageArray count]>0)
            {
                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
            }
        }
        else if ([receiver isEqualToString:exchanger_username] && [sourceid isEqualToString:exchange_id]&&[[[response objectForKey:@"message"]valueForKey:@"type"]isEqualToString:@"share_location"])
        {
            NSMutableDictionary *messagedetaildict = [NSMutableDictionary dictionary];
            [messagedetaildict setObject:[NSString stringWithFormat:@"%@%@",resizemediaurl,[[NSUserDefaults standardUserDefaults]objectForKey:@"photo"]] forKey:@"userImage"];
            [messagedetaildict setObject:[[NSUserDefaults standardUserDefaults]objectForKey:@"user_name"] forKey:@"userName"];
            [messagedetaildict setObject:[[response objectForKey:@"message"]valueForKey:@"chatTime"] forKey:@"chatTime"];
            
            NSString *latEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lat"];
            
            NSString *lngEiffelTower = [[response objectForKey:@"message"]valueForKey:@"lon"];
            [messagedetaildict setObject:latEiffelTower forKey:@"latitude"];
            [messagedetaildict setObject:lngEiffelTower forKey:@"longitude"];
            
            NSMutableDictionary *dict = [NSMutableDictionary new];
            [dict setObject:messagedetaildict forKey:@"message"];
            [dict setObject:@"share_location" forKey:@"type"];
            [dict setObject:[response objectForKey:@"sender"] forKey:@"receiver"];
            [dict setObject:[response objectForKey:@"receiver"] forKey:@"sender"];
            [getChatMessageArray addObject:dict];
            [chatTableView reloadData];
            if ([getChatMessageArray count]>0)
            {
                NSIndexPath* ipath = [NSIndexPath indexPathForRow: [getChatMessageArray count]-1 inSection:0];
                [chatTableView scrollToRowAtIndexPath: ipath atScrollPosition: UITableViewScrollPositionTop animated:NO];
            }
            
        }
        
    }
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end

