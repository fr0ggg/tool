-- DECESPUGLIATORE (stella J, melee): i giri di falce tutt'attorno restano. Al primo colpo e poi ogni quattro
-- il filo becca i SASSOLINI nascosti nell'erba: "TING! TING! TING!", tre sassi schizzano in aria e
-- piovono sul nemico, ognuno col suo cerchietto d'avviso. Poi "FILO FINITO!": la testina si svita e parte
-- rotolando come una trottola lungo la riga accesa per terra, lo centra ("TONC!") e lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(140, 135, 125)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local GRASS = Color3.fromRGB(90, 190, 70)
	local LINE = Color3.fromRGB(120, 220, 90)

	local function pebbles(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, G.pos(e))
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		S.show("props", A + d * 3 + UP, { c = GRASS, n = 8, mode = "wedge", dur = 0.6 })
		for i = 1, 3 do
			G.after((i - 1) * 0.15, function()
				if not (u.alive and e.alive) then
					return
				end
				local from = S.ground(G.pos(u) + d * 3 + side * (i - 2) * 1.5) + UP * 0.5
				local P = S.ground(G.pos(e) + side * (i - 2) * 1.2)
				S.say(from + UP * 2, "TING!", Color3.new(1, 1, 1), 0.4)
				S.warn(P, 2.6, 0.7, c)
				local sz = 0.8 + i * 0.25
				local rock = S.part({ shape = "Ball", size = Vector3.new(sz, sz * 0.8, sz), color = STONE, mat = "Slate", life = 1.2 })
				S.fly(rock, from, P + UP * 0.5, 0.7, 9, function()
					S.fx("thud", { pos = P, r = 2 })
					S.hit(u, P, 2.6, 2.5 * k, { knock = 6, fx = item.fx, bag = w })
					S.fade(rock, 0.3)
				end, 2)
			end, "decespugliatore")
		end
		local P2, B, dd
		S.seq({
			{ 1.0, function()
				if not (u.alive and e.alive) then
					return
				end
				A = S.ground(G.pos(u))
				P2 = S.ground(G.pos(e))
				dd = G.flatDir(A, P2)
				if dd.Magnitude < 0.5 then
					dd = d
				end
				local len = math.clamp((P2 - A).Magnitude + 4, 8, 30)
				B = A + dd * len
				S.say(u.model, "FILO FINITO!", LINE, 0.7)
				S.part({ size = Vector3.new(3.4, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.7, cf = S.face(A + dd * (len / 2) + UP * 0.1, dd) })
				S.warn(P2, 3, 0.7, c)
			end },
			{ 1.7, function()
				if not (u.alive and B) then
					return
				end
				local head = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.4, 2.4), color = cO, life = 1.2 })
				local str1 = S.part({ size = Vector3.new(4.6, 0.12, 0.12), color = LINE, neon = true, life = 1.2 })
				local str2 = S.part({ size = Vector3.new(0.12, 0.12, 4.6), color = LINE, neon = true, life = 1.2 })
				local seen, last = {}, A + UP * 1.5
				S.anim(0.4, function(a)
					local p = A:Lerp(B, a) + UP * 1.5
					local spin = CFrame.Angles(0, a * 40, 0)
					head.CFrame = CFrame.new(p) * spin * CFrame.Angles(0, 0, math.pi / 2)
					str1.CFrame = CFrame.new(p) * spin
					str2.CFrame = CFrame.new(p) * spin
					S.sweep(u, last, p, 2.3, 5 * k, { knock = 26, up = 6, stun = 0.6, fx = item.fx, bag = w }, seen)
					last = p
				end, function()
					S.show("label", B + UP * 5, { tx = "TONC!", c = cO, size = 1.1 })
					S.fly(head, B + UP * 1.5, S.ground(B + dd * 3) + UP * 0.4, 0.4, 3)
					S.fade(head, 0.7)
					S.remove(str1)
					S.remove(str2)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.sassiT or -10) < 3.5 then
				return
			end
			w.sassiT = G.now()
			pebbles(ps, item, w)
		end,
	}
end
