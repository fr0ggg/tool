-- PIASTRA PER CAPELLI (stella J, melee): i colpi che scottano restano. Al primo colpo e poi ogni quarto,
-- sul nemico cala dall'alto una PIASTRA gigante aperta a V, rosa e nera ("STIRA E LISCIA!", il cerchio e'
-- l'avviso). "CLAC!": le due piastre si chiudono su di lui con uno sbuffo di vapore, "FSSS...", e lo
-- tengono stretto. Poi la piastra scorre verso l'alto come quando si liscia una ciocca, lo tira su con se'
-- e in cima lo lascia andare con un colpo di polso: "PIASTRATO!", e lui vola via tutto liscio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 30, 40)
	local PINK = Color3.fromRGB(255, 120, 190)
	local STEAM = Color3.fromRGB(240, 240, 250)

	local function press(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cA = item.colors[1] or BLACK
		local cB = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local H = 7 * sz
		local L = 2.6
		local plates, pads = {}, {}
		for i = 1, 2 do
			plates[i] = S.part({ size = Vector3.new(0.5, H, 2.2 * sz), color = cA, life = L })
			pads[i] = S.part({ size = Vector3.new(0.2, H * 0.7, 1.8 * sz), color = cB, neon = true, life = L })
		end
		local hinge = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = cB, life = L })
		-- y = altezza della cerniera sopra i piedi del nemico, open = apertura delle piastre (radianti)
		local st = { y = H + 10, open = 0.45 }
		S.loop(function()
			if not hinge.Parent then
				return false
			end
			local top = S.face(P + UP * st.y, d)
			hinge.CFrame = top
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local arm = top * CFrame.Angles(0, 0, s * st.open) * CFrame.new(s * 0.5, -H / 2, 0)
				plates[i].CFrame = arm
				pads[i].CFrame = arm * CFrame.new(-s * 0.3, -H * 0.1, 0)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = H + 10 - 9.6 * S.ease.out(a)
		end)
		S.say(hinge, "STIRA E LISCIA!", c, 0.7)
		S.warn(P, 3 * sz, 0.75, c)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.open = 0.45 * (1 - a) + 0.03
				end)
				S.show("label", P + UP * (H + 2), { tx = "CLAC!", c = cB, size = 1.1 })
				S.show("smoke", P + UP * 3, { c = STEAM, n = 6, r = 2 })
				S.hit(u, P, 3 * sz, 4 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = w })
				S.warn(P, 3.5 * sz, 0.75, c)
			end },
			{ 0.95, function()
				S.say(P + UP * (H + 1), "FSSS...", STEAM, 0.6)
				-- comincia a scorrere piano verso l'alto
				S.anim(0.5, function(a)
					st.y = H + 0.4 + 1.5 * a
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				local y0 = st.y
				S.anim(0.2, function(a)
					st.y = y0 + 7 * a
					st.open = 0.03 + 0.5 * a
				end)
				S.show("label", P + UP * (H + 6), { tx = "PIASTRATO!", c = cB, size = 1.3 })
				S.show("sparkle", P + UP * 4, { c = cB, c2 = STEAM, n = 10 })
				S.hit(u, P, 3.5 * sz, 8 * k, { knock = 10, up = 36, fx = item.fx, bag = w })
			end },
			{ 1.95, function()
				for i = 1, 2 do
					S.fade(plates[i], 0.3)
					S.fade(pads[i], 0.3)
				end
				S.fade(hinge, 0.3)
				S.show("smoke", P + UP * (H + 6), { c = STEAM, n = 5 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			press(ps, item, w)
		end,
	}
end
