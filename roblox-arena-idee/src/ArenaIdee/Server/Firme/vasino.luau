-- VASINO (stella F, colpo dal cielo): sopra il nemico compare a mezz'aria una finestrella con le persiane.
-- Le persiane si spalancano, una vocina grida "ATTENTI SOTTO!" e a terra si accende il cerchio. Giu' cade
-- il vasino, che atterra a testa in giu' proprio in testa al nemico: "BONG!". Lui barcolla col vasino in
-- testa mentre il vasino suona la sua musichetta da "BRAVO!", poi il vasino salta via con un "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(240, 220, 170)
	local SHUTTER = Color3.fromRGB(70, 140, 90)
	local BLUE = Color3.fromRGB(80, 140, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cb = item.colors[2] or BLUE
			local cfx = G.fxColor(item.fx, cb)
			local R = (item.x and item.x.radius or 6) * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local t = S.enemy(u, 55)
				local at = S.ground(t and G.pos(t) or (spot or S.front(u, 16)))
				local f = G.flatDir(at, G.pos(u))
				local side = Vector3.new(-f.Z, 0, f.X)
				local W = at + UP * 15
				-- la finestrella: muro, vano scuro, davanzale, due persiane
				local wall = S.part({ size = Vector3.new(6, 5, 0.6), cf = S.face(W, f) * CFrame.new(0, 0, 0.5), color = WALL, mat = "Brick", life = 4 })
				local hole = S.part({ size = Vector3.new(3, 3, 0.2), cf = S.face(W, f) * CFrame.new(0, 0, 0.15), color = Color3.fromRGB(30, 25, 30), life = 4 })
				local sill = S.part({ size = Vector3.new(3.6, 0.3, 1), cf = S.face(W - UP * 1.6, f) * CFrame.new(0, 0, -0.3), color = Color3.new(1, 1, 1), life = 4 })
				local sh = { S.part({ size = Vector3.new(1.5, 3, 0.15), color = SHUTTER, mat = "Wood", life = 4 }), S.part({ size = Vector3.new(1.5, 3, 0.15), color = SHUTTER, mat = "Wood", life = 4 }) }
				local open = 0
				local function shut()
					for s = 1, 2 do
						local sg = (s == 1) and -1 or 1
						local hinge = S.face(W, f) * CFrame.new(sg * 1.5, 0, -0.1)
						if sh[s].Parent then
							sh[s].CFrame = hinge * CFrame.Angles(0, -sg * open * 2, 0) * CFrame.new(-sg * 0.75, 0, 0)
						end
					end
				end
				shut()
				S.anim(0.35, function(a)
					open = S.ease.back(a)
					shut()
				end)
				local potty = S.model(item, { height = 1.6 * sz })
				S.remove(potty, 4.5)
				S.place(potty, S.face(W - UP * 0.6, f) * CFrame.new(0, 0, -0.4))
				S.say(W + UP * 3, "ATTENTI SOTTO!", cb, 0.9)
				S.warn(at, R, 0.9, cfx)
				local victim = nil
				S.seq({
					-- il vasino si ribalta fuori dal davanzale e cade
					{ 0.45, function()
						if not potty.Parent then
							return
						end
						local p0 = W - UP * 0.6 - f * 0.4
						S.anim(0.45, function(a)
							if potty.Parent then
								local p = p0:Lerp(at + UP * 4.5, a * a)
								S.place(potty, S.face(p, f) * CFrame.Angles(math.pi * math.min(1, a * 2), 0, 0))
							end
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 6, { tx = "BONG!", c = cb, size = 1.3 })
						S.fx("pop", { pos = at + UP * 4, r = 2, c = cb })
						local _, list = S.hit(u, at, R, 12 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = rec })
						victim = list and list[1] and list[1].u
						if victim then
							S.status(victim, "confuse", 1.6, 1, u)
							S.say(victim.model or G.pos(victim), "EHI!", Color3.new(1, 1, 1), 0.6)
						else
							S.fx("thud", { pos = at, r = 2 })
						end
						S.anim(0.35, function(a)
							open = 1 - a
							shut()
						end)
					end },
				})
				-- il vasino resta in testa e suona; poi POP
				S.loop(function(dt, tt)
					if not potty.Parent or tt > 2.5 then
						return false
					end
					if tt < 0.9 then
						return true
					end
					local head
					if victim and victim.alive then
						head = G.pos(victim) + UP * 2.6
					else
						head = at + UP * 0.8
					end
					S.place(potty, S.face(head, f) * CFrame.Angles(math.pi + math.sin(tt * 9) * 0.25, 0, 0))
					return true
				end, 3)
				G.after(1.3, function()
					if potty.Parent then
						S.say(potty, "BRAVO! ♪", cb, 0.9)
						S.show("glyphs", potty, { tx = "♪♫", c = cb, n = 6, mode = "rise", dur = 1.1 })
					end
				end, "vasino")
				G.after(1.95, function()
					local c = (victim and victim.alive) and S.ground(G.pos(victim)) or at
					S.warn(c, 4, 0.6, cfx)
					G.after(0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", c + UP * 6, { tx = "POP!", c = cb })
						S.hit(u, c, 4, 4 * k, { knock = 30, up = 20, fx = item.fx, bag = rec })
						if potty.Parent then
							local p0 = S.cf(potty).Position
							S.fly(potty, p0, S.ground(p0 + f * 5), 0.5, 5, function()
								S.fx("poof", { pos = S.ground(p0 + f * 5), r = 2, c = cb })
								S.remove(potty)
							end, 2)
						end
						S.fade(wall, 0.4)
						S.fade(hole, 0.4)
						S.fade(sill, 0.4)
						S.fade(sh[1], 0.4)
						S.fade(sh[2], 0.4)
					end, "vasino pop")
				end, "vasino")
			end, "vasino")
		end,
	}
end
