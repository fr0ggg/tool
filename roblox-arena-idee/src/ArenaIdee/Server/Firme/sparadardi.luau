-- SPARADARDI (stella J, shoot): le freccette di spugna a raffica restano. Al primo colpo e poi ogni otto
-- parte una raffica speciale: sei freccette con la ventosa volano sul nemico e gli restano ATTACCATE
-- addosso, "SCHLOP!", come gli aculei di un porcospino di spugna. Per un secondo dondolano e lampeggiano
-- (e' l'avviso) mentre lui se le porta in giro, poi si staccano una dopo l'altra: "POP! POP! POP!",
-- ognuna un pizzico, e lui resta tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local BLUE = Color3.fromRGB(50, 120, 230)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local N = 6

	local function hedgehog(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cBody = item.colors[2] or BLUE
		local cCup = G.fxColor(item.fx, item.colors[1] or ORANGE)
		local darts = {}
		local life = 3
		for i = 1, N do
			local a = (i - 1) * math.pi * 2 / N
			local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6 + UP * (0.6 + (i % 3) * 0.7)
			darts[i] = {
				body = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.35, 0.35), color = cBody, life = life }),
				cup = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.7, 0.7), color = cCup, transp = 1, life = life }),
				off = off, stuck = false, gone = false, ph = i,
			}
		end
		local function put(dt_, p, out)
			local tip = p
			local dir = out.Magnitude > 0.01 and out.Unit or UP
			local cf = CFrame.lookAt(tip + dir * 0.8, tip + dir * 2)
			dt_.body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			dt_.cup.CFrame = CFrame.lookAt(tip, tip + dir) * CFrame.Angles(0, math.pi / 2, 0)
		end
		S.say(u.model, "RAFFICA SPECIALE!", YELLOW, 0.7)
		local from = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
		for i = 1, N do
			local dd = darts[i]
			G.after((i - 1) * 0.05, function()
				if not (e.alive and dd.body.Parent) then
					return
				end
				S.fly(dd.body, from, G.pos(e) + dd.off, 0.3, 1.5, function()
					dd.stuck = true
				end)
			end, "sparadardi")
		end
		G.after(0.6, function()
			if e.alive then
				S.show("label", G.pos(e) + UP * 5, { tx = "SCHLOP!", c = cCup, size = 1 })
				S.warn(S.ground(G.pos(e)), 2.5, 0.9, cCup)
				S.say(G.pos(e) + UP * 3, "PORCOSPINO!", YELLOW, 0.8)
			end
		end, "sparadardi")
		-- le freccette seguono il nemico e dondolano
		S.loop(function(dt, t)
			if not (darts[1].body.Parent and e.alive) then
				for i = 1, N do
					S.remove(darts[i].body)
					S.remove(darts[i].cup)
				end
				return false
			end
			local c = G.pos(e)
			local blink = (t > 0.6 and math.floor(t * 8) % 2 == 0)
			for i = 1, N do
				local dd = darts[i]
				if dd.stuck and not dd.gone then
					dd.cup.Transparency = 0
					dd.cup.Color = blink and YELLOW or cCup
					local wob = Vector3.new(math.sin(t * 18 + dd.ph), math.cos(t * 15 + dd.ph), 0) * 0.35
					put(dd, c + dd.off * 0.55, dd.off + wob)
				end
			end
			return t < life
		end, life)
		-- si staccano una alla volta: un pizzico ciascuna
		for i = 1, N do
			G.after(1.5 + (i - 1) * 0.14, function()
				local dd = darts[i]
				if not (u.alive and dd.stuck and dd.body.Parent) then
					return
				end
				dd.gone = true
				S.hitOne(u, e, 2 * k, { knock = 3, fx = item.fx, bag = w })
				S.show("label", dd.body.Position + UP, { tx = "POP!", c = YELLOW, size = 0.6 })
				local p = dd.body.Position
				S.fly(dd.body, p, S.ground(p + dd.off * 4), 0.5, 3, nil, 2)
				S.fade(dd.cup, 0.3)
				S.remove(dd.body, 0.6)
				if i == N then
					S.status(e, "confuse", 1.5, 1, u)
					S.show("sparkle", G.pos(e) + UP * 2, { c = cCup, n = 8 })
				end
			end, "sparadardi")
		end
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 or G.now() - (w.spugnaT or -10) < 3.5 then
				return
			end
			w.spugnaT = G.now()
			hedgehog(ps, item, w)
		end,
	}
end
