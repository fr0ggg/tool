-- PENDOLO DI NEWTON (stella O, melee): i cinque colpetti clic-clac restano. Al primo colpo e poi ogni quattro,
-- accanto al nemico spunta una culla di Newton gigante e lui diventa la sesta pallina della fila! Una pallina
-- si alza, "CLIC...", scende, e la spinta passa attraverso le altre fino a lui (il cerchio e' l'avviso).
-- Poi "E ORA DUE!": se ne alzano due, e dall'altra parte ne schizzano fuori due: "CLAC CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local N = 5
	local R = 1.2 -- raggio delle palline
	local H = 8.5 -- altezza della sbarra
	local LS = H - 2.4 -- lunghezza dei fili

	local function cradle(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.culla = G.now() + 3.8
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 90))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		-- la pallina 5 tocca il nemico, le altre in fila verso di te
		local piv = {}
		for i = 1, N do
			piv[i] = P - d * (2 * R * (N - i) + R + 1.1) + UP * H
		end
		local mid = (piv[1] + piv[N]) / 2
		local span = (piv[N] - piv[1]).Magnitude + 3
		local bar = S.part({ size = Vector3.new(0.5, 0.5, span), color = cB, mat = "Metal", cf = CFrame.lookAt(mid, mid + d), life = L })
		local posts = {}
		for j = 1, 2 do
			local top = mid + d * (span / 2) * (j == 1 and -1 or 1)
			posts[j] = S.part({ size = Vector3.new(0.5, H, 0.5), color = cB, mat = "Metal", cf = CFrame.new(top - UP * (H / 2)), life = L })
		end
		local balls, wires, ang = {}, {}, {}
		for i = 1, N do
			ang[i] = 0
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(2 * R, 2 * R, 2 * R), color = cS, mat = "Metal", life = L })
			wires[i] = S.part({ size = Vector3.new(0.12, LS, 0.12), color = cB, life = L })
		end
		local function bpos(i)
			return piv[i] + (d * math.sin(ang[i]) - UP * math.cos(ang[i])) * LS
		end
		S.loop(function()
			if not balls[1].Parent then
				return false
			end
			for i = 1, N do
				local b = bpos(i)
				balls[i].CFrame = CFrame.new(b)
				wires[i].CFrame = CFrame.lookAt((piv[i] + b) / 2, b, side) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			return u.alive
		end, L)
		S.show("label", mid + UP * 3, { tx = "CLIC CLAC?", c = cS, size = 0.8 })
		-- n palline si alzano dalla tua parte e n schizzano fuori dalla parte del nemico
		local function round(n, t0, dmg, opts, word)
			G.after(t0, function()
				if not (u.alive and balls[1].Parent) then
					return
				end
				S.warn(P, 3, 1.1, c)
				S.say(balls[1], n == 1 and "CLIC..." or "E ORA DUE!", cS, 0.7)
				S.anim(0.45, function(a)
					for i = 1, n do
						ang[i] = -1.05 * S.ease.out(a)
					end
				end)
			end, "newton alza")
			G.after(t0 + 0.65, function()
				S.anim(0.22, function(a)
					for i = 1, n do
						ang[i] = -1.05 * (1 - a * a)
					end
				end, function()
					if not (u.alive and balls[1].Parent) then
						return
					end
					for i = n + 1, N - n do
						S.show("sparkle", balls[i].Position, { c = c, n = 3 })
					end
					S.anim(0.18, function(a)
						for i = N - n + 1, N do
							ang[i] = 0.95 * S.ease.out(a)
						end
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = word, c = c, size = 0.8 + n * 0.3 })
						S.hit(u, P, 3, dmg * k, opts)
						S.anim(0.3, function(a)
							for i = N - n + 1, N do
								ang[i] = 0.95 * (1 - a)
							end
						end)
					end)
				end)
			end, "newton cade")
		end
		round(1, 0.25, 6, { knock = 0, stun = 0.6, fx = item.fx, bag = bag }, "CLIC!")
		round(2, 1.65, 9, { knock = 22, up = 7, fx = item.fx, bag = bag }, "CLAC CLAC!")
		G.after(3.2, function()
			S.fade(bar, 0.4)
			for j = 1, 2 do
				S.fade(posts[j], 0.4)
			end
			for i = 1, N do
				S.fade(balls[i], 0.4)
				S.fade(wires[i], 0.4)
			end
		end, "newton via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.culla or 0) then
				return
			end
			cradle(ps, item, w)
		end,
	}
end
