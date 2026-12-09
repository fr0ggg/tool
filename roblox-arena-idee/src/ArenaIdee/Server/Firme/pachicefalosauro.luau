-- PACHICEFALOSAURO (stella I, move): lo scatto a testa bassa resta. In piu' ti spunta in testa una CUPOLA
-- d'osso con i bitorzoli: "TESTA DURA!". Punti il nemico (cerchio a terra), lo prendi di testa e lo mandi
-- per aria come un pallone: "BONK!". Mentre ricade sotto di lui si accende un secondo cerchio: salti e lo
-- ribatti di testa al volo, "DOPPIO BONK!", e resta a contare le stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 215, 170)

	local function header(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(200, 150, 70)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 80))
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		-- la cupola d'osso con i bitorzoli tutto intorno
		local dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, mat = "Slate", life = 3.4 })
		local knobs = {}
		for i = 1, 5 do
			knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = BONE, mat = "Slate", life = 3.4 })
		end
		local st = { s = 0.2, glow = 0 }
		S.anim(0.4, function(a)
			st.s = 0.2 + 0.8 * S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not (dome.Parent and u.alive and u.root) then
				return false
			end
			local d = 2.4 * sz * st.s
			local top = u.root.CFrame * CFrame.new(0, 2.6 + d * 0.25, 0)
			dome.Size = Vector3.new(d, d * 0.8, d)
			dome.CFrame = top
			dome.Color = c1:Lerp(Color3.new(1, 1, 0.8), st.glow * (0.5 + 0.5 * math.sin(t * 25)))
			for i = 1, 5 do
				local a = i * (2 * math.pi / 5)
				if knobs[i].Parent then
					knobs[i].CFrame = top * CFrame.new(math.cos(a) * d * 0.48, -d * 0.12, math.sin(a) * d * 0.48)
				end
			end
			return t < 3.3
		end, 3.4)
		S.say(u.model, "TESTA DURA!", c, 0.8)
		local P
		S.seq({
			-- punta il nemico
			{ 0.35, function()
				local e = u.alive and S.enemy(u, 40)
				if not e then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, 4 * sz, 0.75, c)
				st.glow = 1
			end },
			-- primo colpo di testa: in aria come un pallone
			{ 1.1, function()
				if not (P and u.alive and u.root) then
					return
				end
				local d = G.flatDir(G.pos(u), P)
				local dist = math.min((Vector3.new(P.X, 0, P.Z) - Vector3.new(G.pos(u).X, 0, G.pos(u).Z)).Magnitude - 3, 30)
				if dist > 1 then
					G.motion(u, "dash", d * (dist / 0.2), 0.2)
				end
				S.show("label", P + UP * 6, { tx = "BONK!", c = c, size = 1.1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 4 * sz, 7 * k, { knock = 0, up = 34, stun = 0.9, fx = item.fx, bag = bag })
			end },
			-- ricade: secondo cerchio sotto di lui
			{ 1.3, function()
				if P and u.alive then
					S.warn(P, 4.5 * sz, 0.65, c1)
					S.say(P + UP * 9, "OCCHIO...", c, 0.6)
				end
			end },
			-- salto e doppio colpo di testa al volo
			{ 1.95, function()
				if not (P and u.alive and u.root) then
					return
				end
				G.motion(u, "impulse", Vector3.new(0, 30, 0))
				S.show("label", P + UP * 8, { tx = "DOPPIO BONK!", c = c1, size = 1.4 })
				S.show("ring", P + UP * 2, { c = BONE, r = 5 })
				S.shake(P, 0.4)
				local _, list = S.hit(u, P, 4.5 * sz, 9 * k, { knock = 45, up = 10, stun = 0.6, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.show("glyphs", list[j].u.model, { tx = "*", c = Color3.fromRGB(255, 240, 120), n = 5, mode = "orbit" })
				end
				st.glow = 0
			end },
			{ 2.8, function()
				S.fade(dome, 0.4)
				for i = 1, 5 do
					S.fade(knobs[i], 0.4)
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
			header(ps, item)
		end,
	}
end
