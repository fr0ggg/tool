-- VERNICE ROVESCIATA (stella N, trap): le pozze che confondono restano. In piu' tra te e il nemico un
-- barattolo si rovescia, "OPS!", e la vernice scorre in tre strisce (rossa, gialla e blu) fino a una pozza
-- sotto di lui. E parte la lezione dei colori: "ROSSO + GIALLO..." la pozza diventa "= ARANCIONE!" e schizza;
-- "GIALLO + BLU..." "= VERDE!" e schizza di nuovo; infine "ROSSO + BLU..." "= VIOLA!": lo schizzo piu' grosso
-- lo lancia via tutto colorato e confuso (il cerchio avvisa prima di ogni schizzo).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 60, 70)
	local YEL = Color3.fromRGB(250, 210, 50)
	local BLUE = Color3.fromRGB(60, 140, 235)
	local CAN = Color3.fromRGB(200, 205, 210)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local LEN = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { RED, YEL, BLUE }
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(P - d * LEN)
				local L = 3.5
				local can = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 2, 2), color = item.colors[2] or CAN, mat = "Metal", life = 1.4 })
				S.anim(0.3, function(a)
					if can.Parent then
						can.CFrame = CFrame.lookAt(A - d * 1.2 + UP * 1, A + UP * 1) * CFrame.Angles(-1.5 * S.ease.bounce(a), 0, 0) * CFrame.new(0, 0.1, 0) * FLAT
					end
				end)
				S.say(A + UP * 4, "OPS!", RED, 0.5)
				local strip = {}
				for i = 1, 3 do
					strip[i] = S.part({ size = Vector3.new(1.3, 0.12, 0.1), color = cols[i], life = L })
				end
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.14, 1, 1), color = Color3.new(1, 1, 1), life = L, cf = CFrame.new(P + UP * 0.07) * FLAT })
				-- w[i] = quanto e' "gonfia" la striscia i (si gonfia quando versa nella pozza)
				local st = { len = 0, w = { 1, 1, 1 } }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					for i = 1, 3 do
						local mid = A + d * (st.len / 2) + side * ((i - 2) * 1.3) + UP * 0.08
						strip[i].Size = Vector3.new(1.3 * st.w[i], 0.12 * st.w[i], math.max(0.1, st.len))
						strip[i].CFrame = CFrame.lookAt(mid, mid + d)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.len = LEN * a
					local r = 0.5 + 8.5 * a * a
					pool.Size = Vector3.new(0.14, r, r)
				end)
				-- una "somma" di colori: le due strisce si gonfiano, la pozza cambia colore e schizza
				local function mix(t0, i1, i2, word, col, dmg, r, big)
					local hint = { "ROSSO", "GIALLO", "BLU" }
					S.seq({
						{ t0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.warn(P, r, 0.6, col)
							S.say(P - d * 3 + UP * 5, hint[i1] .. " + " .. hint[i2] .. "...", cols[i1], 0.6)
							S.anim(0.5, function(a)
								local s = 1 + math.sin(a * math.pi) * 0.8
								st.w[i1] = s
								st.w[i2] = s
								if pool.Parent then
									pool.Color = pool.Color:Lerp(col, a)
								end
							end)
						end },
						{ t0 + 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							if pool.Parent then
								pool.Color = col
							end
							S.show("label", P + UP * 6, { tx = "= " .. word .. "!", c = col, size = big and 1.5 or 1.1 })
							S.show("props", P + UP * 2, { c = col, c2 = Color3.new(1, 1, 1), n = big and 14 or 7, mode = "ball", size = 0.5 })
							if big then
								S.fx("geyser", { c = col, pos = P, r = 3.5 })
								S.shake(P, 0.6)
							end
							local _, list = S.hit(u, P, r, dmg * k, { knock = big and 24 or 4, up = big and 14 or 0, stun = big and 0.5 or 0, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.show("tint", list[j].u, { c = col, c2 = cols[i1], dur = 1.4 })
								if big then
									S.status(list[j].u, "confuse", 2.2, 1, u)
								else
									S.status(list[j].u, "slow", 0.8, 1, u)
								end
							end
						end },
					})
				end
				mix(0.55, 1, 2, "ARANCIONE", Color3.fromRGB(250, 140, 40), 4, 4.5, false)
				mix(1.3, 2, 3, "VERDE", Color3.fromRGB(70, 190, 80), 4, 4.5, false)
				mix(2.05, 1, 3, "VIOLA", Color3.fromRGB(150, 70, 200), 8, 5, true)
				G.after(3.0, function()
					for i = 1, 3 do
						S.fade(strip[i], 0.4)
					end
					S.fade(pool, 0.4)
				end, "vernice colori")
			end, "vernice colori")
		end,
	}
end
