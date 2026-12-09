-- FACEPALM (stella F, colpo): ti porti una mano alla fronte, "CHE DISASTRO...". Davanti al nemico una
-- manona gigante fa lo stesso: si tira indietro e apre le dita (cerchio a terra)... "SPLAT!", gli si
-- spiaccica in faccia. Poi scivola giu' lentissima lungo la faccia con un lungo "UFFFF..." e lo schiaccia
-- verso terra lasciandolo lento; alla fine scrolla le dita sconsolata, "BAH!", e se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 190, 160)
	local PINK = Color3.fromRGB(255, 120, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local skin = item.colors[1] or SKIN
			local c = G.fxColor(item.fx, item.colors[2] or PINK)
			local R = 4 * math.clamp(item.size or 1, 0.8, 1.5)
			S.say(u.model, "CHE DISASTRO...", skin, 1)
			S.show("glyphs", u, { tx = "...", c = skin, n = 2, mode = "rise", dur = 0.8 })
			-- la mano: palmo, quattro dita e pollice
			local palm = S.part({ size = Vector3.new(4, 4.5, 0.9), color = skin, life = 3.6 })
			local fingers = {}
			local fx = { -1.5, -0.5, 0.5, 1.5 }
			for i = 1, 4 do
				fingers[i] = S.part({ size = Vector3.new(0.85, 2.8, 0.75), color = skin, life = 3.6 })
			end
			local thumb = S.part({ size = Vector3.new(0.9, 2.2, 0.75), color = skin, life = 3.6 })
			local function put(cf, spread)
				palm.CFrame = cf
				for i = 1, 4 do
					fingers[i].CFrame = cf * CFrame.new(fx[i], 2.25, 0) * CFrame.Angles(0, 0, -fx[i] * spread) * CFrame.new(0, 1.4, 0)
				end
				thumb.CFrame = cf * CFrame.new(2.1, -0.4, 0) * CFrame.Angles(0, 0, -0.5 - spread) * CFrame.new(0, 1.1, 0)
			end
			put(CFrame.new(G.pos(u) + UP * 30), 0)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local d0 = G.flatDir(G.pos(u), at)
				S.warn(at, R, 1, c)
				local back = at - d0 * 6 + UP * 5
				local face = at - d0 * 1.4 + UP * 4
				local function cfAt(p, tilt)
					return CFrame.lookAt(p, p + d0) * CFrame.Angles(tilt, 0, 0)
				end
				-- si tira indietro aprendo le dita
				S.anim(0.8, function(a)
					put(cfAt(back + UP * (1 - a) * 3, -0.35 * a), 0.25 * a)
				end, function()
					-- SPLAT
					S.anim(0.2, function(a)
						put(cfAt(back:Lerp(face, a * a), -0.35 * (1 - a)), 0.25)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 6, { tx = "SPLAT!", c = c, size = 1.3 })
						S.shake(at, 1)
						local _, list = S.hit(u, at, R, 10 * k, { knock = 5, stun = 0.7, fx = item.fx, bag = rec })
						for i = 1, math.min(#list, 3) do
							S.show("glyphs", list[i].u, { tx = "*", c = c, n = 4, mode = "orbit", dur = 1 })
						end
						-- scivola giu' lungo la faccia
						S.say(palm, "UFFFF...", skin, 1)
						S.anim(1, function(a)
							put(cfAt(face - UP * 2.6 * a, 0.25 * a), 0.25 - 0.15 * a)
						end, function()
							if S.alive(rec) and u.alive then
								S.hit(u, at, R, 4 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = rec })
								S.fx("thud", { pos = at, r = R })
							end
							-- scrolla le dita e se ne va
							S.say(palm, "BAH!", skin, 0.6)
							local p0 = face - UP * 2.6
							S.anim(0.6, function(a)
								put(cfAt(p0 - d0 * 4 * a + UP * 3 * a, 0.25), 0.1 + math.sin(a * 30) * 0.2)
							end, function()
								S.fade(palm, 0.3)
								S.fade(thumb, 0.3)
								for i = 1, 4 do
									S.fade(fingers[i], 0.3)
								end
							end)
						end)
					end)
				end)
			end, "facepalm")
		end,
	}
end
