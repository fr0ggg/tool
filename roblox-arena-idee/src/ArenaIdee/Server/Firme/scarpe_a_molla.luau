-- SCARPE A MOLLA (stella M, buff): i salti altissimi restano. In piu' ai tuoi lati spuntano due SCARPONI
-- giganti sulle molle, "SBOING!", che saltellano fino al nemico e gli atterrano ai fianchi. Fanno lo scherzo
-- dei lacci: i lacci volano e gli si annodano attorno, "LACCI LEGATI!" (il cerchio e' l'avviso), e lui resta
-- incollato. Poi gli scarponi saltano via in direzioni opposte: i lacci si tendono e "TWANG!", lo sparano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 155, 165)
	local RED = Color3.fromRGB(220, 50, 50)
	local LACE = Color3.fromRGB(250, 250, 240)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function shoes(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[2] or RED
		local cM = item.colors[1] or GREY
		local c = G.fxColor(item.fx, LACE)
		local L = 3.4
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local sh = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local o = { pos = O + side * (s * 3), hop = 0, squash = 1, lace = 0, s = s, coil = {} }
			o.model = S.prop("shoe", "sneaker", { cS, LACE, cM }, 2.4)
			S.remove(o.model, L)
			for j = 1, 3 do
				o.coil[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = cM, mat = "Metal", life = L })
			end
			o.rope = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, transp = 1, life = L })
			sh[i] = o
		end
		S.loop(function(dt, t)
			if not sh[1].rope.Parent then
				return false
			end
			for i = 1, 2 do
				local o = sh[i]
				local g = o.pos + UP * o.hop
				for j = 1, 3 do
					o.coil[j].CFrame = CFrame.new(g + UP * (0.25 + (j - 1) * 0.55 * o.squash)) * VERT
				end
				local top = g + UP * (0.6 + 1.1 * o.squash)
				if o.model.Parent then
					S.place(o.model, S.face(top + UP * 1, G.flatDir(top, P).Magnitude > 0.1 and G.flatDir(top, P) or d))
				end
				if o.lace > 0 then
					local a, b = top + UP * 1.2, P + UP * 2
					o.rope.Transparency = 0
					o.rope.Size = Vector3.new(o.lace, o.lace, (b - a).Magnitude)
					o.rope.CFrame = CFrame.lookAt(a:Lerp(b, 0.5), b)
				else
					o.rope.Transparency = 1
				end
			end
			return true
		end, L)
		S.say(u.model, "SBOING!", cS, 0.6)
		-- un salto ad arco da dove sta a "to"
		local function jump(o, to, time, h, fin)
			local from = o.pos
			o.squash = 0.4
			S.anim(time, function(a)
				o.pos = from:Lerp(to, a)
				o.hop = h * 4 * a * (1 - a)
				o.squash = 0.4 + 0.8 * math.min(1, a * 3)
			end, function()
				o.hop = 0
				o.squash = 0.5
				S.anim(0.15, function(a)
					o.squash = 0.5 + 0.5 * a
				end)
				if fin then
					fin()
				end
			end)
		end
		for i = 1, 2 do
			local o = sh[i]
			jump(o, O:Lerp(P, 0.5) + side * (o.s * 3), 0.4, 5)
			G.after(0.45, function()
				if i == 1 and e.alive then
					P = S.ground(G.pos(e))
				end
				jump(o, P + side * (o.s * 3.5), 0.4, 5, function()
					S.show("label", o.pos + UP * 4, { tx = "TUMP!", c = cM, size = 0.7 })
				end)
			end, "scarpe salto")
		end
		S.seq({
			{ 0.95, function()
				S.say(P + UP * 6, "LACCI LEGATI!", c, 0.8)
				S.warn(P, 3.5, 0.7, c)
				for i = 1, 2 do
					local o = sh[i]
					S.anim(0.3, function(a)
						o.lace = 0.3 * a
					end)
				end
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "NODO!", c = c, size = 0.9 })
				local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
			end },
			{ 1.9, function()
				S.warn(P, 4, 0.65, cS)
				for i = 1, 2 do
					local o = sh[i]
					jump(o, P + side * (o.s * 11), 0.6, 6)
					S.anim(0.6, function(a)
						o.lace = 0.3 + 0.15 * math.sin(a * 30)
						o.rope.Color = c:Lerp(cS, a)
					end)
				end
			end },
			{ 2.55, function()
				for i = 1, 2 do
					sh[i].lace = 0
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TWANG!", c = cS, size = 1.3 })
				S.show("ring", P + UP, { c = c, r = 5 })
				S.hit(u, P, 4, 8 * k, { knock = 10, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				for i = 1, 2 do
					local o = sh[i]
					jump(o, o.pos + side * (o.s * 4), 0.45, 9)
					if o.model.Parent then
						S.fade(o.model, 0.5)
					end
					for j = 1, 3 do
						S.fade(o.coil[j], 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				shoes(ps, item)
			end, "scarpe a molla")
		end,
	}
end
