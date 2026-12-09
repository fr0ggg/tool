-- FINESTRA (stella S, move): apri la finestra e salti fuori piu' in la', come sempre. In piu' davanti al
-- nemico sale da terra una finestra col vetro APPENA LAVATO: il tergivetro fa "SQUIIIK!" ed e' cosi' pulita
-- che non si vede quasi piu'. "PULITISSIMA!"... e la finestra gli scivola addosso: "TONK!" (il cerchio e'
-- l'avviso), sul vetro resta stampata l'impronta del naso. Poi la finestra e' di quelle A BILICO: gira su
-- se stessa come una paletta e lo lancia in aria, "FLIP!". "...E ADESSO CHI LA RIPULISCE?"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local BLUE = Color3.fromRGB(60, 150, 230)
	local RUBBER = Color3.fromRGB(40, 40, 50)
	local W, H = 6, 6

	local function vetro(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or WHITE
		local cG = item.colors[2] or GLASS
		local c = G.fxColor(item.fx, BLUE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local bars = {}
		local bsz = { Vector3.new(W + 0.6, 0.5, 0.5), Vector3.new(W + 0.6, 0.5, 0.5), Vector3.new(0.5, H, 0.5), Vector3.new(0.5, H, 0.5) }
		local boff = { CFrame.new(0, H / 2, 0), CFrame.new(0, -H / 2, 0), CFrame.new(-W / 2, 0, 0), CFrame.new(W / 2, 0, 0) }
		for i = 1, 4 do
			bars[i] = S.part({ size = bsz[i], color = cF, life = L })
		end
		local glass = S.part({ size = Vector3.new(W, H, 0.12), color = cG, mat = "Glass", transp = 0.85, life = L })
		local stick = S.part({ size = Vector3.new(0.25, 0.25, 2.2), color = c, life = L })
		local blade = S.part({ size = Vector3.new(2.4, 0.35, 0.3), color = RUBBER, life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(1.6, 2, 0.1), color = WHITE, transp = 1, life = L })
		-- off: distanza dal nemico; rise: fuori da terra; ang: giro "a bilico"; sq: tergivetro (x, y) o nil
		local st = { off = 4, rise = 0, ang = 0, sq = Vector2.new(-2, 2) }
		S.loop(function()
			if not glass.Parent then
				return false
			end
			local ctr = P - d * st.off + UP * (4.2 - 9 * (1 - st.rise))
			local f = CFrame.lookAt(ctr, ctr + d) * CFrame.Angles(st.ang, 0, 0)
			for i = 1, 4 do
				bars[i].CFrame = f * boff[i]
			end
			glass.CFrame = f
			nose.CFrame = f * CFrame.new(0, 0.6, -0.12)
			if st.sq then
				blade.CFrame = f * CFrame.new(st.sq.X, st.sq.Y, 0.3)
				stick.CFrame = f * CFrame.new(st.sq.X, st.sq.Y - 0.3, 1.3)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.out(a)
		end)
		S.seq({
			{ 0.3, function()
				S.say(glass, "VETRO APPENA LAVATO...", c, 0.7)
				S.anim(0.6, function(a)
					local row = math.floor(a * 3)
					local x = (row % 2 == 0) and (-2 + 4 * (a * 3 - row)) or (2 - 4 * (a * 3 - row))
					st.sq = Vector2.new(x, 2 - row * 1.8)
				end, function()
					st.sq = nil
					S.fade(blade, 0.2)
					S.fade(stick, 0.2)
				end)
				S.show("label", P + UP * 8, { tx = "SQUIIIK!", c = cG, size = 0.8 })
			end },
			{ 0.7, function()
				S.warn(P, 3.5, 0.7, c)
				S.show("sparkle", glass, { c = WHITE, n = 8 })
				S.say(P + UP * 9, "PULITISSIMA!", WHITE, 0.6)
			end },
			{ 1.4, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.off = 4 - 3.2 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONK!", c = c, size = 1.1 })
					S.hit(u, P, 3.2, 5 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					nose.Transparency = 0.5
					S.anim(0.3, function(a)
						st.off = 0.8 + 1.7 * a
					end)
				end)
			end },
			{ 1.95, function()
				S.say(glass, "A BILICO!", cF, 0.6)
				S.warn(P, 4, 0.65, c)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FLIP!", c = cG, size = 1.3 })
				S.anim(0.4, function(a)
					st.ang = -math.pi * 2 * S.ease.out(a)
				end)
				S.hit(u, P, 4, 8 * k, { knock = 14, up = 26, fx = item.fx, bag = bag })
			end },
			{ 3.05, function()
				S.say(glass, "...E ADESSO CHI LA RIPULISCE?", cF, 0.6)
				for i = 1, 4 do
					S.fade(bars[i], 0.4)
				end
				S.fade(glass, 0.4)
				S.fade(nose, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				vetro(ps, item)
			end, "finestra")
		end,
	}
end
