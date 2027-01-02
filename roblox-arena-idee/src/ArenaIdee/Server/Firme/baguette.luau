-- BAGUETTE (stella F, arma da mischia): i colpi normali restano. Al primo colpo e poi ogni 4 la baguette
-- trema "CRICK... CRICK..." e a terra si disegna una lunga striscia dorata davanti a te (l'avviso). Poi
-- fai l'AFFONDO: dalla punta escono uno dopo l'altro nuovi pezzi di pane, come un cannocchiale, fino a
-- 18 passi. Chi viene infilzato vola via, la punta si spezza "CRUNCH!" e piove una nuvola di briciole
-- che rallenta chi ci passa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRUST = Color3.fromRGB(200, 140, 60)
	local CRUMB = Color3.fromRGB(240, 215, 160)
	local SEG = 6

	local function lunge(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = item.colors[1] or CRUST
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local L = 18 * sz
		local d = S.dir(u, ps.aim)
		local from = G.pos(u)
		local y = from.Y + 0.5
		item.ready = math.max(item.ready or 0, G.now() + 1.4)
		S.say(u.model, "CRICK... CRICK...", CRUMB, 0.6)
		local mid = S.ground(from + d * (L / 2 + 1))
		local lane = S.part({ size = Vector3.new(2.6, 0.08, L), cf = S.face(mid + UP * 0.1, d), color = CRUMB, neon = true, transp = 0.5, life = 1.3 })
		S.warn(S.ground(from + d * L), 3, 0.6, CRUMB)
		local segs = {}
		G.after(0.6, function()
			S.fade(lane, 0.3)
			if not (u.alive and u.root and w.item == item) then
				return
			end
			from = G.pos(u)
			y = from.Y + 0.5
			S.say(u.model, "AFFONDO!", c, 0.5)
			G.motion(u, "dash", d * 10, 0.15)
			local seen = {}
			local segLen = L / SEG
			for i = 1, SEG do
				G.after((i - 1) * 0.05, function()
					if not u.alive then
						return
					end
					local th = 1.3 - i * 0.08
					local a = Vector3.new(from.X, y, from.Z) + d * (1.5 + (i - 1) * segLen)
					local b = a + d * segLen
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(segLen + 0.3, th, th), cf = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), color = i % 2 == 0 and c or CRUST, mat = "Sand", life = 1.4 })
					local hits = S.sweep(u, a, b, 2, (i == SEG and 9 or 4) * k, { knock = 45, up = 12, fx = item.fx, bag = w }, seen)
					for j = 1, #hits do
						S.show("label", G.pos(hits[j]) + UP * 4, { tx = "TOC!", c = CRUMB, size = 0.7 })
					end
				end, "baguette")
			end
			-- la punta si spezza e piovono briciole
			G.after(SEG * 0.05 + 0.25, function()
				local tip = Vector3.new(from.X, y, from.Z) + d * (1.5 + L)
				S.show("label", tip + UP * 3, { tx = "CRUNCH!", c = CRUST })
				S.show("props", tip, { c = CRUMB, n = 10, mode = "cube", size = 0.4 })
				S.fx("cloud", { pos = S.ground(tip - d * 3), r = 5, time = 1.6, c = CRUMB })
				for i = SEG, 1, -1 do
					local s = segs[i]
					if s and s.Parent then
						G.after((SEG - i) * 0.04, function()
							if s.Parent then
								S.fade(s, 0.25)
							end
						end, "baguette")
					end
				end
				-- briciole: chi resta nella nuvola rallenta (la nuvola si vede gia')
				local spot = S.ground(tip - d * 3)
				G.after(0.5, function()
					if u.alive then
						S.hit(u, spot, 5, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = w })
					end
				end, "baguette")
			end, "baguette")
		end, "baguette")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return lunge(ps, item, w)
		end,
	}
end
