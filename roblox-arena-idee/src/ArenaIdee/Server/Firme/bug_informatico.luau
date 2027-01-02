-- BUG INFORMATICO (stella G, evocazione): gli insetti di codice saltano addosso come sempre. Ogni tanto uno
-- entra in LOOP INFINITO e corre in tondo attorno al nemico lasciando una scia di zeri e uni. Il gioco va in
-- tilt: attorno al nemico compare a scatti un CUBO A SCACCHI viola e nero, la "TEXTURE MANCANTE!", e lui ci
-- resta chiuso dentro. "RENDERING..." (il cerchio e' l'avviso)... "CARICATO!": il cubo salta in mille
-- quadretti e lo sbalza via tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CODE = Color3.fromRGB(60, 255, 90)
	local MAGENTA = Color3.fromRGB(255, 0, 220)
	local BLACK = Color3.fromRGB(15, 15, 18)

	local function glitch(me, t, rec)
		if not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CODE)
		local P = S.ground(G.pos(t))
		S.hold(me, 2.3)
		S.say(me.model, "LOOP INFINITO!", c, 0.9)
		S.warn(P, 3, 1.2, c)
		local from = me.pos or P
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			local ang = (a * a) * math.pi * 5
			local ring = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.6
			me.pos = S.ground(a < 0.15 and from:Lerp(ring, a / 0.15) or ring)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			if math.random() < 0.12 then
				S.show("glyphs", me.pos + UP, { tx = "01", c = c, n = 2, mode = "rise", dur = 0.5 })
			end
		end)
		-- il cubo a scacchi: 8 cubetti che compaiono a scatti
		local cubes = {}
		local CS = 2.4
		for i = 1, 8 do
			local x = (i % 2 == 1) and -1 or 1
			local y = (math.floor((i - 1) / 2) % 2 == 0) and 0 or 1
			local z = (i <= 4) and -1 or 1
			local odd = ((x + z) / 2 + y) % 2 == 0
			cubes[i] = S.part({
				size = Vector3.new(CS, CS, CS),
				cf = CFrame.new(P + Vector3.new(x * CS / 2, CS / 2 + y * CS, z * CS / 2)),
				color = odd and MAGENTA or BLACK, neon = odd, transp = 1, life = 2.4,
			})
		end
		S.loop(function(dt, tt)
			if tt > 1.2 or not S.alive(rec) then
				return false
			end
			if tt > 0.5 then
				for i = 1, 8 do
					cubes[i].Transparency = (math.random() < tt / 1.2) and 0 or 0.8
				end
			end
			return true
		end, 1.3)
		S.seq({
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, 8 do
					cubes[i].Transparency = 0
				end
				S.show("label", P + UP * 7, { tx = "TEXTURE MANCANTE!", c = MAGENTA, size = 1 })
				S.show("glitch", P + UP * 2, { c = MAGENTA, dur = 0.6 })
				S.hit(me, P, 3, 5 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				S.warn(P, 4.5, 0.65, c)
				S.say(P + UP * 6, "RENDERING...", c, 0.6)
			end },
			{ 1.85, function()
				for i = 1, 8 do
					local q = cubes[i]
					if q.Parent then
						local out = q.Position - P
						out = Vector3.new(out.X, 0, out.Z).Unit
						S.fly(q, q.Position, S.ground(q.Position + out * 6), 0.4, 3)
						S.fade(q, 0.45)
					end
				end
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CARICATO!", c = c, size = 1.2 })
				S.show("props", P + UP * 2, { c = MAGENTA, c2 = BLACK, n = 10, mode = "cube", size = 0.4 })
				local _, list = S.hit(me, P, 4.5, 7 * k, { knock = 20, up = 6, fx = item.fx, bag = rec })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1.8, 1, me)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- un bug alla volta: i glitch partono sfalsati
			rec.bugN = (rec.bugN or 0) + 1
			u.special = {
				next = G.now() + 0.2 + (rec.bugN - 1) * 2.2,
				every = 6.6,
				range = 25,
				pause = 2.3,
				fn = function(me, t)
					return glitch(me, t, rec)
				end,
			}
		end,
	}
end
