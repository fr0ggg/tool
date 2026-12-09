-- VERITA' (stella T, beam): il raggio della verita' blocca chi colpisce, come sempre. Al primo colpo e poi
-- ogni quattro, si dimostra il proverbio: le bugie hanno le gambe corte, e la verita'... LUNGHISSIME! Da te
-- parte un cartello bianco e oro con scritto "VERITA'" su due gambe altissime: tre falcate enormi fino al
-- nemico, "TOC!... TOC!...", e dove sta per posare il piede si accende un cerchio. Al terzo passo pianta il
-- piedone accanto a lui, "TUM!", e lo fa saltare. Poi saluta: "LE BUGIE NON MI STANNO DIETRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(250, 210, 80)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local H = 9

	local function go(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[2] or WHITE
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(6, (P - O).Magnitude - 1.5)
		local L = 3.2
		local sign = S.part({ size = Vector3.new(4.4, 2.4, 0.4), color = cW, life = L })
		local band = S.part({ size = Vector3.new(4.8, 0.4, 0.5), color = cG, mat = "Metal", life = L })
		local leg, foot = {}, {}
		for i = 1, 2 do
			leg[i] = S.part({ size = Vector3.new(0.45, H, 0.45), color = cG, life = L })
			foot[i] = S.part({ size = Vector3.new(1.4, 0.6, 2.4), color = cW, life = L })
		end
		local f = { O + d * 1.5 - sd * 1, O + d * 1.5 + sd * 1 }
		S.loop(function()
			if not sign.Parent then
				return false
			end
			local mid = (f[1] + f[2]) / 2
			local hip = mid + UP * (H - 1)
			sign.CFrame = S.face(hip + UP * 1.4, -d)
			band.CFrame = S.face(hip + UP * 0.1, -d)
			for i = 1, 2 do
				local top = hip + sd * (i == 1 and -0.9 or 0.9)
				local ft = f[i]
				local l = math.max(0.5, (top - ft).Magnitude)
				leg[i].Size = Vector3.new(0.45, l, 0.45)
				leg[i].CFrame = CFrame.lookAt((top + ft) / 2, ft) * CFrame.Angles(math.pi / 2, 0, 0)
				foot[i].CFrame = S.face(ft + UP * 0.3, d)
			end
			return u.alive
		end, L)
		S.say(sign, "VERITA'", cG, 2)
		local function stride(i, to, t0, big)
			G.after(t0, function()
				if not u.alive then
					return
				end
				local from = f[i]
				S.warn(to, big and 4 or 1.8, big and 0.95 or 0.4, c)
				S.anim(big and 0.95 or 0.4, function(a)
					local ea = big and math.min(1, a * a * 1.15) or a
					f[i] = from:Lerp(to, ea) + UP * (big and 5 or 3) * math.sin(math.pi * ea)
				end, function()
					f[i] = to
					if big then
						if not u.alive then
							return
						end
						S.hit(u, to, 4, 8 * k, { up = 30, knock = 10, stun = 0.5, fx = item.fx, bag = w })
						S.show("label", to + UP * 6, { tx = "TUM!", c = cG, size = 1.4 })
						S.shake(to, 2)
					else
						S.show("label", to + UP * 3, { tx = "TOC!", c = cW, size = 0.7 })
					end
				end)
			end, "verita passo")
		end
		stride(1, O + d * (dist / 3) - sd * 1, 0.05, false)
		stride(2, O + d * (dist * 2 / 3) + sd * 1, 0.5, false)
		stride(1, P - d * 0.5, 0.95, true)
		S.seq({
			{ 2.1, function()
				if sign.Parent then
					S.say(sign, "LE BUGIE NON MI STANNO DIETRO!", cW, 0.8)
				end
			end },
			{ 2.7, function()
				for _, p in ipairs({ sign, band, leg[1], leg[2], foot[1], foot[2] }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.vtT or -10) < 3 then
				return
			end
			w.vtT = G.now()
			G.after(0.1, function()
				go(ps, item, w)
			end, "verita")
		end,
	}
end
