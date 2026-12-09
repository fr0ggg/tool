-- LUCIDATRICE (stella J, mount): la lucidatrice scivola e carica come sempre. Ogni tanto pero' le prende la
-- smania: "TROPPA CERA!", trema col disco che gira a mille e poi fa un giro completo attorno al nemico,
-- srotolando dietro di se' il FILO DELLA CORRENTE. "AGGROVIGLIATO!": il filo si stringe e lo lega come un
-- salame. Poi la lucidatrice scappa via in linea retta e "STRAPPO!": il filo tira e lo fa girare e volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CABLE = Color3.fromRGB(30, 30, 35)
	local SHINE = Color3.fromRGB(255, 250, 220)

	local function tangle(me, t, rec)
		local model = me.model
		if me.filo or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(220, 50, 50))
		me.filo = true
		S.hold(me, 2.8)
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 5
		local N = 10
		local start = math.atan2(-d.Z, -d.X)
		-- disco lucidante sotto la macchina
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = item.colors[2] or SHINE, mat = "Metal", life = 3.4 })
		local wire = {}
		for i = 1, N do
			wire[i] = S.part({ size = Vector3.new(0.35, 0.35, 2 * math.pi * R / N + 0.3), color = CABLE, life = 3.4, transp = 1 })
		end
		-- st.n = pezzi di filo stesi, st.r = raggio del cappio, st.lift = altezza del cappio
		local st = { n = 0, r = R, lift = 0.4, rate = 6 }
		S.loop(function(dt, tt)
			if not (pad.Parent and me.alive) then
				return false
			end
			local g = S.ground(me.pos)
			pad.CFrame = CFrame.new(g + UP * 0.25) * CFrame.Angles(0, tt * st.rate, math.pi / 2)
			for i = 1, N do
				local a = start + (i - 0.5) * 2 * math.pi / N
				local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.r + UP * st.lift
				wire[i].Transparency = (i <= st.n) and 0 or 1
				wire[i].Size = Vector3.new(0.35, 0.35, 2 * math.pi * st.r / N + 0.3)
				wire[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			return tt < 3.3
		end, 3.4)
		S.say(model, "TROPPA CERA!", c, 0.8)
		S.show("sparkle", O + UP * 1, { c = SHINE, n = 10 })
		S.anim(0.4, function(a)
			st.rate = 6 + a * 30
		end)
		S.warn(P, R + 1, 1.5, c)
		S.seq({
			-- il giro attorno al nemico, srotolando il filo
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "GIRA GIRA!", SHINE, 0.6)
				S.anim(0.8, function(a)
					if not me.alive then
						return
					end
					local ang = start + a * 2 * math.pi
					me.pos = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
					me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					st.n = math.floor(a * N + 0.5)
				end)
			end },
			-- il cappio si stringe
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "AGGROVIGLIATO!", c = c, size = 1.1 })
				S.anim(0.25, function(a)
					st.r = R - a * 3.6
					st.lift = 0.4 + a * 1.8
				end)
				local _, list = S.hit(me, P, R + 1, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2, 1, me)
				end
				S.warn(P, 3, 0.65, c)
			end },
			-- scappa via e il filo tira
			{ 2.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local A = me.pos
				local B = S.ground(A + G.flatDir(P, A) * 10)
				S.anim(0.25, function(a)
					if me.alive then
						me.pos = A:Lerp(B, a)
					end
				end)
				S.show("label", P + UP * 7, { tx = "STRAPPO!", c = SHINE, size = 1.3 })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				local _, list = S.hit(me, P, 3.2, 9 * k, { knock = 45, up = 16, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1, 1, me)
				end
				st.n = 0
			end },
			{ 2.6, function()
				S.fade(pad, 0.3)
				me.filo = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return tangle(me, t, rec)
				end,
			}
		end,
	}
end
