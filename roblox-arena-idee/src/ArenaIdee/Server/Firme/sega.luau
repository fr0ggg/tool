-- SEGA (stella J, melee): i tre tagli avanti e indietro restano. Al primo colpo e poi ogni quarto, dal cielo
-- cade attorno al nemico una CASSA DA PRESTIGIATORE con le stelline (cerchio d'avviso): "NIENTE TRUCCHI!".
-- Una sega gigante la taglia a meta' avanti e indietro, "ZIC! ZAC! ZIC!", tra sbuffi di segatura; la meta'
-- di sopra scivola via di lato, "TA-DAAN!"... e torna al suo posto di colpo, "CLONK!", sbalzando fuori il nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(110, 50, 170)
	local STAR = Color3.fromRGB(255, 220, 70)
	local DUST = Color3.fromRGB(225, 195, 140)

	local function trick(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cBox = item.colors[2] and item.colors[2]:Lerp(PURPLE, 0.6) or PURPLE
		local cSaw = item.colors[1] or Color3.fromRGB(200, 205, 215)
		local c = G.fxColor(item.fx, STAR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.1
		local low = S.part({ size = Vector3.new(4, 3, 4), color = cBox, mat = "Wood", transp = 0.15, life = L })
		local high = S.part({ size = Vector3.new(4, 3, 4), color = cBox, mat = "Wood", transp = 0.15, life = L })
		local stars = {}
		for i = 1, 4 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = L })
		end
		local blade = S.part({ size = Vector3.new(6.5, 0.12, 1.4), color = cSaw, mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(1.2, 0.5, 0.9), color = item.colors[2] or Color3.fromRGB(140, 90, 50), mat = "Wood", life = L })
		local st = { y = 12, slide = 0, saw = 0, sawOn = false }
		local side = Vector3.new(-d.Z, 0, d.X)
		S.loop(function(dt, t)
			if not low.Parent then
				return false
			end
			local base = S.face(P + UP * (1.5 + st.y), d)
			low.CFrame = base
			local hi = base * CFrame.new(st.slide, 3, 0)
			high.CFrame = hi
			for i = 1, 4 do
				local cf = (i <= 2) and base or hi
				stars[i].CFrame = cf * CFrame.new((i % 2 == 0) and 1 or -1, 0.4, 2.05)
			end
			local sx = st.sawOn and math.sin(t * 22) * 1.6 or 6
			blade.CFrame = base * CFrame.new(sx, 1.5, 0)
			grip.CFrame = base * CFrame.new(sx + 3.6, 1.5, 0)
			return true
		end, L)
		S.say(u.model, "NIENTE TRUCCHI!", c, 0.8)
		S.warn(P, 3, 0.8, c)
		S.anim(0.8, function(a)
			st.y = 12 * (1 - S.ease.bounce(a))
		end, function()
			S.fx("thud", { pos = P, r = 3 })
			st.sawOn = true
		end)
		local function cut(i)
			if not (u.alive and low.Parent) then
				return
			end
			local tx = { "ZIC!", "ZAC!", "ZIC!" }
			S.show("label", P + UP * 6 + side * ((i % 2 == 0) and 2 or -2), { tx = tx[i], c = cSaw, size = 0.9 })
			S.show("smoke", P + UP * 3, { c = DUST, n = 3 })
			S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.35, fx = item.fx, bag = w })
		end
		S.seq({
			{ 1.1, function() cut(1) end },
			{ 1.4, function() cut(2) end },
			{ 1.7, function() cut(3) end },
			{ 1.9, function()
				if not (u.alive and low.Parent) then
					return
				end
				st.sawOn = false
				S.anim(0.3, function(a)
					st.slide = 3.5 * S.ease.out(a)
				end)
				S.show("label", P + UP * 7, { tx = "TA-DAAN!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 5, { c = c, n = 8 })
				S.warn(P, 3, 0.6, cBox)
			end },
			{ 2.5, function()
				if not (u.alive and low.Parent) then
					return
				end
				S.anim(0.1, function(a)
					st.slide = 3.5 * (1 - a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "CLONK!", c = cSaw, size = 1.3 })
					S.shake(P, 0.6)
					S.hit(u, P, 3, 7 * k, { knock = 24, up = 12, stun = 0.7, fx = item.fx, bag = w })
				end)
			end },
			{ 2.75, function()
				S.fade(low, 0.3)
				S.fade(high, 0.3)
				S.fade(blade, 0.3)
				S.fade(grip, 0.3)
				for i = 1, 4 do
					S.fade(stars[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cassaBusy or 0) then
				return
			end
			w.cassaBusy = G.now() + 2.9
			trick(ps, item, w)
		end,
	}
end
