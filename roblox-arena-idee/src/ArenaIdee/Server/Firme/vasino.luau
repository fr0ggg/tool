-- VASINO (stella F, colpo dal cielo): sopra il nemico compare a mezz'aria una finestrella con le persiane.
-- Le persiane si spalancano, "ATTENTI SOTTO!", e dal davanzale il vasino scende appeso a una corda e
-- comincia a DONDOLARE come un pendolo: il primo passaggio gli sfiora i capelli ("FIUU!"), la corda cala,
-- il secondo lo manca per un pelo ("QUASI!"), la corda cala ancora... e al terzo: "DONG!". "TERZO PIANO, CONSEGNATO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(240, 220, 170)
	local SHUTTER = Color3.fromRGB(70, 140, 90)
	local BLUE = Color3.fromRGB(80, 140, 230)
	local ROPE = Color3.fromRGB(200, 170, 120)
	local H = 15

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cb = item.colors[2] or BLUE
			local cfx = G.fxColor(item.fx, cb)
			local R = (item.x and item.x.radius or 6) * sz * 0.8
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 55)
				local at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
				local f = G.flatDir(at, G.pos(u))
				if f.Magnitude < 0.1 then
					f = Vector3.new(0, 0, 1)
				end
				local side = Vector3.new(-f.Z, 0, f.X)
				local W = at + UP * H
				local L = 3.4
				local wall = S.part({ size = Vector3.new(6, 5, 0.6), cf = S.face(W, f) * CFrame.new(0, 0, 0.5), color = WALL, mat = "Brick", life = L })
				local hole = S.part({ size = Vector3.new(3, 3, 0.2), cf = S.face(W, f) * CFrame.new(0, 0, 0.15), color = Color3.fromRGB(30, 25, 30), life = L })
				local sill = S.part({ size = Vector3.new(3.6, 0.3, 1), cf = S.face(W - UP * 1.6, f) * CFrame.new(0, 0, -0.3), color = Color3.new(1, 1, 1), life = L })
				local sh = { S.part({ size = Vector3.new(1.5, 3, 0.15), color = SHUTTER, mat = "Wood", life = L }), S.part({ size = Vector3.new(1.5, 3, 0.15), color = SHUTTER, mat = "Wood", life = L }) }
				local rope = S.part({ size = Vector3.new(0.15, 0.15, 0.2), color = ROPE, mat = "Fabric", life = L, shadow = false })
				local potty = S.model(item, { height = 1.6 * sz })
				S.remove(potty, L)
				-- open = persiane, len = corda, amp = ampiezza del dondolo, ph = fase
				local st = { open = 0, len = 0.5, amp = 0, ph = 0, spd = 0 }
				local pivot = W - UP * 1.6
				local function shut()
					for s = 1, 2 do
						local sg = (s == 1) and -1 or 1
						local hinge = S.face(W, f) * CFrame.new(sg * 1.5, 0, -0.1)
						if sh[s].Parent then
							sh[s].CFrame = hinge * CFrame.Angles(0, -sg * st.open * 2, 0) * CFrame.new(-sg * 0.75, 0, 0)
						end
					end
				end
				S.loop(function(dt, tt)
					if not potty.Parent then
						return false
					end
					shut()
					st.ph = st.ph + dt * st.spd
					local ang = st.amp * math.cos(st.ph)
					local p = pivot + (side * math.sin(ang) - UP * math.cos(ang)) * st.len
					S.place(potty, S.face(p - UP * 0.8 * sz, f) * CFrame.Angles(0, 0, ang))
					if rope.Parent then
						rope.Size = Vector3.new(0.15, 0.15, math.max(0.2, st.len))
						rope.CFrame = CFrame.lookAt((pivot + p) / 2, p)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.open = S.ease.back(a)
				end)
				S.say(W + UP * 3, "ATTENTI SOTTO!", cb, 0.9)
				-- la corda scende di lato e parte il dondolo: un passaggio in basso ogni 0,5 s
				S.anim(0.3, function(a)
					st.len = 0.5 + 7.5 * a
					st.amp = 0.9 * a
				end, function()
					st.ph = 0
					st.spd = math.pi * 2
				end)
				S.warn(at, R, 1.55, cfx)
				local function lower(to)
					local l0 = st.len
					S.anim(0.15, function(a)
						st.len = l0 + (to - l0) * a
					end)
				end
				S.seq({
					{ 0.55, function()
						S.show("label", at + UP * 9, { tx = "FIUU!", c = cb, size = 0.9 })
					end },
					{ 0.75, function()
						lower(H - 4.5)
						S.say(W + UP * 3, "CALA...", cb, 0.4)
					end },
					{ 1.05, function()
						S.show("label", at + UP * 7, { tx = "QUASI!", c = cb, size = 1 })
					end },
					{ 1.25, function()
						lower(H - 1.8)
						S.say(W + UP * 3, "ANCORA UN PO'...", cb, 0.4)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 6, { tx = "DONG!", c = cb, size = 1.4 })
						S.fx("pop", { pos = at + UP * 2, r = 2.5, c = cfx })
						S.shake(at, 0.5)
						local _, list = S.hit(u, at, R, 13 * k, { knock = 26, up = 10, stun = 0.6, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.4, 1, u)
						end
					end },
					{ 1.9, function()
						S.say(W + UP * 3, "TERZO PIANO, CONSEGNATO!", Color3.new(1, 1, 1), 0.8)
						local l0, a0 = st.len, st.amp
						S.anim(0.6, function(a)
							st.len = l0 + (0.5 - l0) * a
							st.amp = a0 * (1 - a)
						end)
					end },
					{ 2.6, function()
						S.anim(0.3, function(a)
							st.open = 1 - a
						end)
						for _, p in ipairs({ wall, hole, sill, sh[1], sh[2], rope }) do
							S.fade(p, 0.5)
						end
						S.fade(potty, 0.5)
					end },
				})
			end, "vasino")
		end,
	}
end
