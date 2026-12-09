-- SCACCIAPENSIERI (stella I, aura): il "boing boing" che cura chi ti sta vicino resta. In piu' sopra la
-- tua testa si gonfiano tre nuvolette grigie di PENSIERI ("UFFA", "MAH", "BOH"). La linguetta di ferro
-- dello scacciapensieri vibra davanti a te, "BOIIING!", e le scaccia via: le nuvolette rimbalzano come
-- molle verso il nemico, una dopo l'altra, e ognuna gli atterra in testa dentro il suo cerchio: "BOING!".
-- Tu resti con la testa leggera, e la cura normale continua.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(170, 175, 190)
	local IRON = Color3.fromRGB(120, 125, 135)
	local WORDS = { "UFFA", "MAH", "BOH" }

	local function shoo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 255, 170))
		local d = S.dir(u, ps.aim)
		-- la linguetta che vibra davanti a te (telaio a ferro di cavallo + lamella)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = item.colors[1] or IRON, mat = "Metal", life = 2.8 })
		local tongue = S.part({ size = Vector3.new(0.12, 0.12, 2.6), color = item.colors[2] or IRON, mat = "Metal", life = 2.8 })
		local clouds = {}
		for i = 1, 3 do
			clouds[i] = S.part({ shape = "Ball", size = Vector3.new(2, 1.4, 2), color = CLOUD, transp = 0.15, life = 3 })
		end
		local st = { free = {}, buzz = 0 }
		S.loop(function(dt, t)
			if not (ring.Parent and u.alive and u.root) then
				return false
			end
			local H = u.root.Position + d * 2 + UP * 1
			ring.CFrame = S.face(H, d) * CFrame.Angles(0, math.pi / 2, 0)
			tongue.CFrame = S.face(H + d * 1.3, d) * CFrame.Angles(math.sin(t * 60) * 0.12 * st.buzz, 0, 0)
			for i = 1, 3 do
				if not st.free[i] and clouds[i].Parent then
					local a = i * 2.1 + t * 2
					clouds[i].Position = u.root.Position + UP * (4.5 + math.sin(t * 3 + i) * 0.3) + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
				end
			end
			return t < 2.7
		end, 2.8)
		for i = 1, 3 do
			S.say(clouds[i], WORDS[i], Color3.fromRGB(70, 70, 80), 0.9)
		end
		local P = S.ground(G.pos(e))
		local R = 4.5
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.buzz = a
				end)
				S.show("label", u.root.Position + UP * 7, { tx = "BOIIING!", c = c, size = 1.1 })
				S.show("ring", u.root.Position + UP, { c = c, r = 5 })
				S.warn(P, R, 1.6, c)
			end },
		})
		-- le nuvolette rimbalzano una alla volta sul nemico
		for i = 1, 3 do
			S.seq({
				{ 0.6 + (i - 1) * 0.35, function()
					if not (u.alive and clouds[i].Parent) then
						return
					end
					st.free[i] = true
					local from = clouds[i].Position
					local mid = from:Lerp(P, 0.5)
					S.fly(clouds[i], from, S.ground(mid) + UP * 0.8, 0.35, 5, function()
						S.fly(clouds[i], S.ground(mid) + UP * 0.8, P + UP * 4, 0.35, 4)
					end)
				end },
				{ 1.3 + (i - 1) * 0.35, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * (6 + i * 0.7), { tx = "BOING!", c = c, size = 0.9 })
					S.fx("poof", { c = CLOUD, pos = P + UP * 4, r = 2 })
					S.hit(u, P, R, 4 * k, { knock = 6, up = 12, fx = item.fx, bag = bag })
					S.remove(clouds[i])
				end },
			})
		end
		S.seq({
			{ 2.3, function()
				if u.alive and u.model then
					S.say(u.model, "TESTA LEGGERA!", c, 0.8)
					S.show("sparkle", u.model, { c = c, n = 6 })
				end
				S.fade(ring, 0.4)
				S.fade(tongue, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shoo(ps, item)
		end,
	}
end
