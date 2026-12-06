My Dear Data 100 project:

Dear TfL, 

This is a personal data collection and creative coding project, exploring my everyday commute, between Northwood Underground station as well as Farringdon station - my regular commute to university, as well as other locations.

The project records all of the events that shape the experience of travelling through London: I have created a data-logging workflow, using Apple's shortcuts app on my iPhone 17. The purpose of this system is to make recording observations during my commutes, quick and consistent, without having to manually write down every field for each entry - it also provides location information through coordinates, which I can use to map where I was along the Northwood --> Farringdon journey, as well as any other commutes I may have taken during the time period of my research.

The shortcut follows a sequence of actions, with each action contributing a different piece of information to the final record, this is description of the sequence of actions:

1. Captures the current location, both latitude and longitude.
2. Records the date & time, allowing me to distinguish when records were taken etc.
3. Event category selection:

   The shortcut gives me the ability to choose between which event has occurred during my commute, here are the events:

- Waiting or delays
- Crowding or congestion
- Navigation or signage
- Obstruction/accessibility
- Disruptive behaviour
- Environmental condition
- Helpful/positive interaction
- Service/equipment issue
- Other/unsure

4. Impact rating - selecting how impactful or disturbing the event was to my commute. Choose between 1 - Minor, 2 - Notice, 3 - Major.
5. Duration of the event, to record how long the event lasted in seconds. This can include waiting time, but also the duration of other events that occur during the commute.
6. Description - a short written explanation of what happened during the observation.
7. The shortcut then combines the information and then is sent to a notes app onto my phone, in a clean format for me to publish into my "commute_observations.csv" file.

During the later stage of my project, involving the processing sketch - I aim to have all of the data displayed along the tube map of the journeys I have taken, and how far along these events have happened: every single event will be represented as shapes / symbols.

## Credits & Inspiration

### 1. TfL tube map
Reference: https://content.tfl.gov.uk/standard-tube-map.pdf

- **Adapt:** I adapted TfL's tube map, as I saw it as a unique way of representing the data I had collected. I also used TfL's official line colours, e.g. magenta for the Metropolitan line, and applied them in my sketch.
- **Eliminate:** I removed all of the stations and lines I didn't use and only kept the ones on my route. This simplified my sketch and gave a good level of abstraction. The tube map itself is already a great abstraction, because it isn't 1:1 with a real-world map: it has fewer bends and evenly readable spacing.
- **Combine:** I combined the tube map with my real GPS data, collected on my iPhone using an Apple Shortcuts sequence. The sketch works out which two stations each event happened between, and places it the same fraction of the way along that stretch of my map.
- **Put to another use:** The tube map was designed to help people navigate the network. I put it to another use as a canvas for recording what actually happened on my journeys.

### 2. Dear Data (Giorgia Lupi & Stefanie Posavec)

- **Put to another use:** Dear Data used postcards as personal letters between two friends. I put that format to another use by addressing my sketch to TfL ("Dear TfL,"). Instead of sharing personal data with a friend, my data shows the kinds of events a regular commuter faces, e.g. that delays are inevitable, and could help TfL improve by showing which platforms or parts of the line have more issues than others.
- **Substitute:** Lupi and Posavec logged their Dear Data observations by hand. I substituted that with an Apple Shortcuts sequence on my phone, which recorded each event's time, GPS location, type, impact, duration and description as it happened.
