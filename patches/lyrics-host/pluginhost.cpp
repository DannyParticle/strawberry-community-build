/*
 * Strawberry Music Player
 * Copyright 2026, Jonas Kvinge <jonas@jkvinge.net>
 *
 * Strawberry is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * Strawberry is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Strawberry.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#include "config.h"

#include <QCoreApplication>
#include <QDir>
#include <QDockWidget>
#include <QMainWindow>
#include <QMenu>
#include <QMenuBar>
#include <QWidget>

#include "core/application.h"
#include "core/mainwindow.h"
#include "core/player.h"
#include "core/song.h"
#include "core/standardpaths.h"
#include "engine/enginebase.h"
#include "playlist/playlistitem.h"
#include "constants/timeconstants.h"

#include "pluginhost.h"

using namespace Qt::Literals::StringLiterals;

PluginHostImpl::PluginHostImpl(Application *app, MainWindow *window)
    : app_(app), window_(window) {}

PluginHostImpl::~PluginHostImpl() = default;

QMainWindow *PluginHostImpl::main_window() {
  return window_;
}

StrawberryTrackInfo PluginHostImpl::CurrentTrack() const {

  StrawberryTrackInfo info;

  if (!app_ || !app_->player()) {
    return info;
  }

  const PlaylistItemPtr item = app_->player()->GetCurrentItem();
  if (!item) {
    return info;
  }

  const Song song = item->EffectiveMetadata();

  info.id = song.id();
  info.title = song.title();
  info.artist = song.artist();
  info.album = song.album();
  info.file_path = song.url().toLocalFile();
  info.length_ms = song.length_nanosec() / kNsecPerMsec;
  info.has_embedded_lyrics = !song.lyrics().isEmpty();

  return info;

}

qint64 PluginHostImpl::PositionMs() const {

  if (!app_ || !app_->player() || !app_->player()->engine()) {
    return 0;
  }

  return app_->player()->engine()->position_nanosec() / kNsecPerMsec;

}

bool PluginHostImpl::IsPlaying() const {

  if (!app_ || !app_->player() || !app_->player()->engine()) {
    return false;
  }

  return app_->player()->engine()->state() == EngineBase::State::Playing;

}

void PluginHostImpl::SeekToMs(const qint64 position_ms) {

  if (!app_ || !app_->player() || !app_->player()->engine() || position_ms < 0) {
    return;
  }

  app_->player()->engine()->Seek(static_cast<quint64>(position_ms) * kNsecPerMsec);

}

QMenu *PluginHostImpl::AddMenu(const QString &title) {

  if (menus_.contains(title)) {
    return menus_.value(title);
  }

  QMenuBar *menu_bar = window_->menuBar();
  if (!menu_bar) {
    return nullptr;
  }

  QMenu *menu = menu_bar->addMenu(title);
  menus_.insert(title, menu);
  return menu;

}

QDockWidget *PluginHostImpl::AddDockWidget(const QString &title, QWidget *content, Qt::DockWidgetArea area) {

  QDockWidget *dock = new QDockWidget(title, window_);
  dock->setObjectName(u"PluginDock_"_s + title);
  dock->setFeatures(QDockWidget::DockWidgetClosable | QDockWidget::DockWidgetMovable | QDockWidget::DockWidgetFloatable);
  dock->setWidget(content);
  window_->addDockWidget(area, dock);

  return dock;

}

void PluginHostImpl::RemoveDockWidget(QDockWidget *dock) {

  if (!dock) {
    return;
  }

  window_->removeDockWidget(dock);
  delete dock;

}

QString PluginHostImpl::DataDirectory() const {

  const QString path = StandardPaths::WritableLocation(StandardPaths::StandardLocation::AppDataLocation);
  QDir().mkpath(path);
  return path;

}

QString PluginHostImpl::ApplicationDirectory() const {
  return QCoreApplication::applicationDirPath();
}
