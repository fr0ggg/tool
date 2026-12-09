-- BUG INFORMATICO (stella G, evocazione): gli insetti di codice saltano addosso come sempre. Ogni tanto
-- uno entra in LOOP INFINITO: corre in tondo attorno al nemico sempre piu' veloce, lasciando una scia di
-- zeri e uni. Intanto sopra la testa del nemico si impilano cubetti verdi uno sull'altro ("STACK...", il
-- cerchio e' l'avviso), la pila traballa sempre di piu'... e crolla: "OVERFLOW!", i cubetti gli piovono
-- addosso e lo mandano in tilt.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CODE = Color3.fromRGB(60, 255, 90)
	local NC = 6

	local function loop(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CODE)
		local dark = item.colors[2] or Color3.fromRGB(15, 20, 15)
		local R = 4
		local P = S.ground(G.pos(t))
		S.hold(me, 2.6)
		S.say(me.model, "LOOP INFINITO!", c, 1)
		S.warn(P, R, 1.6, c)
		local from = me.pos or P
		local cubes = {}
		-- il bug corre in tondo, sempre piu' veloce
		S.anim(1.6, function(a)
			if not me.alive then
				return
			end
			local ang = (a * a) * math.pi * 6
			local ring = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.4
			me.pos = S.ground(a < 0.15 and from:Lerp(ring, a / 0.15) or ring)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			if math.random() < 0.12 then
				S.show("glyphs", me.pos + UP, { tx = "01", c = c, n = 2, mode = "rise", dur = 0.5 })
			end
		end)
		-- la pila di cubetti cresce e traballa
		for i = 1, NC do
			G.after(0.2 * i, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				cubes[i] = S.part({ size = Vector3.new(1.2, 1.2, 1.2), color = (i % 2 == 0) and c or dark, neon = (i % 2 == 0), life = 2.4 })
				if i == 3 then
					S.show("label", P + UP * 6, { tx = "STACK...", c = c, size = 0.7 })
				end
			end, "bug pila")
		end
		S.loop(function(dt, tt)
			if tt > 1.6 then
				return false
			end
			for i = 1, NC do
				local q = cubes[i]
				if q and q.Parent then
					local sway = math.sin(tt * 9) * 0.08 * i * tt
					q.CFrame = CFrame.new(P + UP * 5) * CFrame.Angles(sway, 0, sway * 0.5) * CFrame.new(0, (i - 1) * 1.25, 0)
				end
			end
			return true
		end, 1.7)
		G.after(1.6, function()
			if not (me.alive and S.alive(rec)) then
				for i = 1, NC do
					S.remove(cubes[i])
				end
				return
			end
			-- crollo: i cubetti cadono sparsi sul nemico
			for i = 1, NC do
				local q = cubes[i]
				if q and q.Parent then
					local land = P + Vector3.new(math.random(-20, 20) / 10, 0.6, math.random(-20, 20) / 10)
					S.fly(q, q.Position, land, 0.25, 1)
					S.fade(q, 0.8)
				end
			end
			G.after(0.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "OVERFLOW!", c = c, size = 1.1 })
				S.show("props", P + UP, { c = c, n = 8, mode = "cube" })
				S.fx("thud", { pos = P, r = R })
				local _, list = S.hit(me, P, R, 9 * k, { knock = 20, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 2, 1, me)
					S.show("glitch", list[j].u, { c = c, dur = 1 })
				end
			end, "bug crollo")
		end, "bug overflow")
		return true
	end

	return {
		onUnit = function(u, rec)
			-- un bug alla volta: i loop partono sfalsati
			rec.bugN = (rec.bugN or 0) + 1
			u.special = {
				next = G.now() + 0.2 + (rec.bugN - 1) * 2.2,
				every = 6.6,
				range = 25,
				pause = 2.6,
				fn = function(me, t)
					return loop(me, t, rec)
				end,
			}
		end,
	}
end
