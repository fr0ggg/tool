-- BONSAI (stella H, potere): diventi piccolo come un alberello in vaso, come sempre. Ma un bonsai va curato:
-- sopra il nemico compaiono due enormi cesoie da giardiniere ("UN TAGLIETTO?") che si spalancano mentre a
-- terra si accende il cerchio verde. "ZAC!": la prima sforbiciata lo pota e fa volare le foglie; le cesoie
-- lo inseguono, si riaprono (nuovo cerchio) e "ZAC ZAC!" la seconda lo spedisce lontano: "POTATURA FATTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local GRIP = Color3.fromRGB(200, 50, 40)
	local LEAF = Color3.fromRGB(80, 150, 60)

	local function shears(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local leaf = G.fxColor(item.fx, item.colors[1] or LEAF)
		local grip = item.colors[2] or GRIP
		local e = S.enemy(u, 36)
		local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		-- due lame e due manici attorno a un perno
		local blades = {}
		for i = 1, 2 do
			blades[i] = {
				b = S.part({ size = Vector3.new(0.6, 0.3, 4.4), color = STEEL, mat = "Metal", life = 3 }),
				h = S.part({ size = Vector3.new(0.7, 0.5, 2.6), color = grip, life = 3 }),
			}
		end
		local pin = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = STEEL, mat = "Metal", life = 3 })
		local st = { at = P, open = 0, d = d }
		local function put()
			local pv = st.at + UP * 3 - st.d * 3.2
			local cf = S.face(pv, st.d)
			pin.CFrame = cf
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local r = cf * CFrame.Angles(0, s * st.open, 0)
				if blades[i].b.Parent then
					blades[i].b.CFrame = r * CFrame.new(0, s * 0.15, -2.2)
					blades[i].h.CFrame = r * CFrame.new(0, s * 0.15, 1.3)
				end
			end
		end
		put()
		S.say(u.model, "UN TAGLIETTO?", leaf, 0.9)
		local function snip(t0, label, dmg, knock, last)
			S.seq({
				{ t0, function()
					if not u.alive then
						return
					end
					local v = S.enemy(u, 36)
					if v and (G.pos(v) - st.at).Magnitude < 14 then
						st.d = G.flatDir(G.pos(u), G.pos(v))
						if st.d.Magnitude < 0.1 then
							st.d = d
						end
						st.at = S.ground(G.pos(v))
					end
					S.warn(st.at, 3.5, 0.7, leaf)
					S.anim(0.4, function(a)
						st.open = 0.55 * S.ease.back(a)
						put()
					end)
				end },
				{ t0 + 0.7, function()
					S.anim(0.08, function(a)
						st.open = 0.55 * (1 - a)
						put()
					end)
					if not u.alive then
						return
					end
					S.show("label", st.at + UP * 6, { tx = label, c = STEEL, size = 1.1 })
					S.show("confetti", st.at + UP * 3, { c = leaf, c2 = Color3.fromRGB(120, 200, 80), n = 10 })
					S.hit(u, st.at, 3.5, dmg * k, { knock = knock, up = last and 25 or 0, fx = item.fx, bag = bag })
				end },
			})
		end
		snip(0, "ZAC!", 7, 8, false)
		snip(1.0, "ZAC ZAC!", 8, 50, true)
		G.after(2.0, function()
			S.say(pin, "POTATURA FATTA!", leaf, 0.8)
			for i = 1, 2 do
				S.fade(blades[i].b, 0.4)
				S.fade(blades[i].h, 0.4)
			end
			S.fade(pin, 0.4)
		end, "cesoie")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shears(ps, item)
		end,
	}
end
