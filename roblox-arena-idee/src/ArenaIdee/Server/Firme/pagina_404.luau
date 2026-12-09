-- ERRORE 404 (stella E, trappola): una finestra bianca con la barra blu spunta in piedi sotto il nemico,
-- con "404" che lampeggia, e si abbatte a terra come un tappeto (cerchio d'avviso). Chi ci resta sopra si
-- sfalda in pixel bianchi e neri ("ERRORE!") e ricompare in un punto a caso dell'arena, confuso, con il
-- cartello "PAGINA NON TROVATA" sulla testa. Poi la finestra scrive "RICARICA..." e si chiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local BAR = Color3.fromRGB(70, 120, 220)

	-- sposta il bersaglio altrove (i giocatori li sposta il server, le creature cambiano posto)
	local function warp(e, dest)
		if not e.alive or e.isBuild or e.anchoredKnock then
			return
		end
		G.fx("blink", { from = G.pos(e), to = dest + UP * 3 })
		if e.isNpc then
			e.pos = dest
		elseif e.root then
			local look = e.root.CFrame.LookVector
			e.root.CFrame = CFrame.lookAt(dest + UP * 3, dest + UP * 3 + Vector3.new(look.X, 0, look.Z + 0.001))
		end
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or WHITE
			local ec = G.fxColor(item.fx, BLACK)
			local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.5)
			S.show("screen", u, { tx = "ERROR_404_NOT_FOUND", c = c, c2 = BAR, dur = 1.2 })
			local at = S.front(u, 10)
			local page = S.part({ size = Vector3.new(R * 2, 0.2, R * 2), color = c, life = 7 })
			local bar = S.part({ size = Vector3.new(R * 2, 0.24, 1), color = BAR, life = 7 })
			local function lay(ang)
				local base = CFrame.new(at + UP * 0.12 + Vector3.new(0, 0, R)) * CFrame.Angles(ang, 0, 0) -- cardine sul bordo
				page.CFrame = base * CFrame.new(0, 0, -R)
				bar.CFrame = base * CFrame.new(0, 0.02, -R * 2 + 0.5)
			end
			lay(math.pi / 2)
			local armed = false
			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 40)
					at = e and S.ground(G.pos(e)) or at
					lay(math.pi / 2)
					S.warn(at, R + 0.5, 0.75, ec)
					S.say(at + UP * 7, "404", ec, 1.6)
					S.anim(0.6, function(a)
						if page.Parent then
							lay(math.pi / 2 * (1 - S.ease.bounce(a)))
						end
					end)
				end },
				{ 1.0, function()
					armed = true
					S.show("label", at + UP * 2, { tx = "404", c = ec, size = 1.2 })
				end },
			})
			local caught = false
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and page.Parent) or t > 6.3 or caught then
					return false
				end
				if not armed then
					return true
				end
				local mid = page.Position
				local list = S.targets(u.team, mid, R)
				local e = list[1] and list[1].u
				if not e then
					return true
				end
				caught = true
				S.status(e, "stun", 0.6, 1, u)
				S.hitOne(u, e, 7 * k, { knock = 0, fx = item.fx, bag = rec })
				S.say(e.model or mid, "ERRORE!", ec, 0.6)
				S.show("glitch", e, { c = c, c2 = ec, dur = 0.6 })
				S.show("props", e, { mode = "cube", c = c, c2 = ec, n = 10, size = 0.4 })
				G.after(0.6, function()
					if not (e.alive and S.alive(rec)) then
						return
					end
					local map = G.Map
					local center = (map and map.center) or mid
					local rad = ((map and map.radius) or 60) * 0.55
					local a = math.random() * math.pi * 2
					local dest = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * rad * (0.4 + math.random() * 0.6))
					warp(e, dest)
					S.status(e, "confuse", 2, 1, u)
					S.say(e.model or dest, "PAGINA NON TROVATA", c, 2)
					S.show("glyphs", dest + UP * 3, { tx = "404", c = ec, n = 4, mode = "burst" })
					if u.alive then
						S.hitOne(u, e, 3 * k, { knock = 0, bag = rec })
					end
				end, "pagina 404")
				-- la finestra si ricarica e si chiude
				S.say(mid + UP * 2, "RICARICA...", BAR, 1)
				S.anim(0.8, function(a)
					if page.Parent then
						page.Size = Vector3.new(R * 2 * (1 - a * 0.95), 0.2, R * 2 * (1 - a * 0.95))
						bar.Transparency = a
					end
				end, function()
					S.remove(page)
					S.remove(bar)
				end)
				return false
			end, 7)
			S.seq({
				{ 6.4, function()
					if page.Parent then
						S.fade(page, 0.5)
						S.fade(bar, 0.5)
					end
				end },
			})
		end,
	}
end
