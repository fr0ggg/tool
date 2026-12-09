-- ECO (stella K, colpo): i tre colpi sonori normali restano. In piu' gridi "OHI!" e dietro al nemico si
-- accendono per terra delle ORME viola, una dopo l'altra, come se l'eco dei suoi passi tornasse a cercarlo:
-- ogni orma rimbomba "tum!... TUM!... TUM!!" sempre piu' forte e piu' vicina (ognuna col suo cerchio).
-- L'ultima e' un'orma gigante che scende dal cielo proprio su di lui: "BUUUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 90, 230)
	local SKY = Color3.fromRGB(130, 210, 255)

	-- un'orma: pianta + tre dita (s = grandezza)
	local function foot(cf, s, color, life)
		local ps = { S.part({ size = Vector3.new(1.2 * s, 0.15 * s, 2 * s), color = color, neon = true, transp = 0.2, life = life, cf = cf }) }
		for i = 1, 3 do
			ps[1 + i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.25, 0.5) * s, color = color, neon = true, transp = 0.2, life = life,
				cf = cf * CFrame.new((i - 2) * 0.45 * s, 0, -1.3 * s) })
		end
		return ps
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cV = item.colors[1] or VIOLET
			local cS = item.colors[2] or SKY
			local c = G.fxColor(item.fx, cV)
			S.say(u.model, "OHI!", cV, 0.6)
			local st = { P = nil, d = dir }
			local TXT = { "tum!", "TUM!", "TUM!!" }
			local DIST = { 8, 5.5, 2.5 }
			local function step(i)
				if not (S.alive(rec) and st.P) then
					return
				end
				local d = st.d
				local side = Vector3.new(-d.Z, 0, d.X)
				local g = S.ground(st.P + d * DIST[i] + side * (((i % 2) == 0) and 0.8 or -0.8))
				local r = (i == 3) and 3.6 or 2.6
				S.warn(g, r, 0.55, c)
				local fp = foot(S.face(g + UP * 0.1, -d), 0.9 + i * 0.15, cV, 1.6)
				G.after(0.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", g + UP * (3 + i), { tx = TXT[i], c = cS, size = 0.7 + i * 0.2 })
					S.show("ring", g + UP * 0.5, { c = cS, r = r + 1.5 })
					S.shake(g, 0.2 + i * 0.1)
					S.hit(u, g, r, (2 + i) * k, { knock = 6, fx = item.fx, bag = rec })
					for j = 1, #fp do
						S.fade(fp[j], 0.6)
					end
				end, "eco orma")
			end
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P, st.d = P, d
					step(1)
				end },
				{ 0.55, function() step(2) end },
				{ 0.9, function() step(3) end },
				{ 1.45, function()
					if not st.P then
						return
					end
					local P = st.P
					local d = st.d
					S.warn(P, 4.2, 0.8, Color3.fromRGB(255, 90, 200))
					S.say(P + UP * 9, "...OHI!!!", cV, 0.7)
					local shadow = S.part({ size = Vector3.new(3.6, 0.1, 6), color = Color3.fromRGB(20, 10, 40), transp = 0.5, life = 1.3,
						cf = S.face(P + UP * 0.06, -d) })
					local top = S.face(P + UP * 16, -d)
					local big = foot(top, 3, cV, 1.6)
					local rel = {}
					for j = 1, #big do
						rel[j] = top:ToObjectSpace(big[j].CFrame)
					end
					S.anim(0.8, function(a)
						local h = 16 - 15.6 * a * a * a
						local cf = S.face(P + UP * h, -d)
						for j = 1, #big do
							if big[j].Parent then
								big[j].CFrame = cf * rel[j]
							end
						end
					end, function()
						S.remove(shadow)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BUUUM!", c = cV, size = 1.5 })
						S.show("ring", P + UP * 0.5, { c = cV, c2 = cS, r = 8 })
						S.fx("quake", { pos = P, r = 5 })
						S.shake(P, 0.7)
						S.hit(u, P, 4.2, 8 * k, { knock = 20, stun = 0.6, fx = item.fx, bag = rec })
						for j = 1, #big do
							S.fade(big[j], 0.5)
						end
					end)
				end },
			})
		end,
	}
end
