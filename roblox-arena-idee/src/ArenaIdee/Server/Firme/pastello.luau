-- PASTELLO (stella S, throw): il pastello lanciato che si pianta resta. In piu' arriva un PASTELLO A CERA
-- gigante che per terra attorno al nemico disegna un SOLE come all'asilo: il tondo e i raggi tutt'attorno
-- (il disegno e' l'avviso). "ORA COLORO!"... ma colora FUORI DAI BORDI: tre scarabocchi a zig-zag gli
-- passano sopra, "SCRIB! SCRIB! SCRIB!". Alla fine il sole disegnato si offende, i raggi si staccano da
-- terra e girano come una girandola: "SOLE ARRABBIATO!", e spazzano via chi c'e' dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 50)
	local YEL = Color3.fromRGB(255, 205, 50)
	local NR = 6

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YEL
		local c = G.fxColor(item.fx, cY)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.5
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4, 1, 1), color = cR, mat = "Plastic", life = L })
		local wrap = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.06, 1.06), color = cY, life = L })
		local tipP = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cR, life = L })
		local function crayon(tip)
			local back = (UP * 1.2 - d * 0.6).Unit
			local ctr = tip + back * 2.3
			local cf = CFrame.lookAt(ctr, tip) * CFrame.Angles(0, math.pi / 2, 0)
			body.CFrame = cf
			wrap.CFrame = cf * CFrame.new(0.5, 0, 0)
			tipP.CFrame = CFrame.new(tip + back * 0.2)
		end
		local function stroke(a, b, w, col, life)
			local p = S.part({ size = Vector3.new(w, 0.08, math.max((b - a).Magnitude, 0.1)), color = col, life = life })
			p.CFrame = CFrame.lookAt((a + b) / 2 + UP * 0.06, b + UP * 0.06)
			return p
		end
		local function ring(i, r)
			local a = math.pi * 2 * i / 8
			return P + (sd * math.cos(a) + d * math.sin(a)) * r
		end
		S.say(P + UP * 7, "COLORIAMO IL SOLE!", cY, 0.8)
		S.warn(P, 4, 1.0, c)
		-- il tondo (8 tratti) in 0.5 s, poi i raggi
		for i = 1, 8 do
			G.after((i - 1) * 0.06, function()
				crayon(ring(i, 3.6))
				stroke(ring(i - 1, 3.6), ring(i, 3.6), 0.35, cY, L - 0.3)
			end, "pastello tondo")
		end
		local rays = {}
		for i = 1, NR do
			G.after(0.5 + (i - 1) * 0.05, function()
				local a = math.pi * 2 * i / NR
				local dv = sd * math.cos(a) + d * math.sin(a)
				crayon(P + dv * 7)
				rays[i] = stroke(P + dv * 4.3, P + dv * 7, 0.45, cY, L - 0.6)
			end, "pastello raggi")
		end
		-- fuori dai bordi: tre scarabocchi a zig-zag
		G.after(0.85, function()
			S.say(P + UP * 7, "ORA COLORO!", cR, 0.6)
			S.warn(P, 3.5, 0.6, c)
		end, "pastello avviso")
		for j = 1, 3 do
			G.after(1.45 + (j - 1) * 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local off = d * ((j - 2) * 1.4)
				local s = (j % 2 == 1) and 1 or -1
				local A = P + off - sd * 6.5 * s + d * 0.8
				local B = P + off + sd * 6.5 * s - d * 0.8
				stroke(A, B, 1.1, cR, 1.6)
				crayon(B)
				S.show("label", B + UP * 3, { tx = "SCRIB!", c = cR, size = 0.7 })
				local seen = {}
				S.sweep(u, A + UP * 2, B + UP * 2, 2, 3 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
			end, "pastello scarabocchio")
		end
		-- il sole arrabbiato: i raggi si alzano e girano
		local st = { spin = 0, lift = 0 }
		G.after(2.1, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.say(P + UP * 7, "SOLE ARRABBIATO!", cY, 0.7)
			S.warn(P, 7, 0.6, c)
			S.fade(body, 0.3)
			S.fade(wrap, 0.3)
			S.fade(tipP, 0.3)
			S.loop(function(dt)
				if not S.alive(rec) then
					return false
				end
				st.spin = st.spin + dt * 9 * st.lift
				for i = 1, NR do
					local r = rays[i]
					if r and r.Parent then
						local a = math.pi * 2 * i / NR + st.spin
						local dv = sd * math.cos(a) + d * math.sin(a)
						local a1 = P + dv * 4.3 + UP * (0.06 + st.lift * 2.5)
						local b1 = P + dv * 7 + UP * (0.06 + st.lift * 2.5)
						r.CFrame = CFrame.lookAt((a1 + b1) / 2, b1) * CFrame.Angles(0, 0, st.lift * 1.4)
					end
				end
				return st.lift > -1 and G.now() < rec.expires
			end, 1.3)
			S.anim(0.4, function(a)
				st.lift = a
			end)
		end, "pastello sole")
		G.after(2.75, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("ring", P + UP * 2, { c = cY, r = 7 })
			S.show("label", P + UP * 6, { tx = "FRRRUM!", c = cY, size = 1.2 })
			S.hit(u, P, 7, 7 * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
			for i = 1, NR do
				if rays[i] then
					S.fade(rays[i], 0.5)
				end
			end
		end, "pastello girandola")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "pastello")
		end,
	}
end
