-- TOAST (stella J, shoot): le fette bollenti a raffica restano. Al primo colpo e poi ogni sesto, sopra il
-- nemico compare una FETTA GIGANTE imburrata che gira in aria come una moneta: "TESTA O... BURRO?" (il
-- cerchio a terra e' l'avviso). Indovina: cade SEMPRE dal lato del burro. "SPLAT!", proprio in testa al
-- nemico. E la pozza di burro che resta lo fa scivolare via con uno "SCIVOLONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(235, 200, 140)
	local CRUST = Color3.fromRGB(165, 105, 55)
	local BUTTER = Color3.fromRGB(255, 225, 110)

	local function burro(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BREAD
		local cC = item.colors[2] or CRUST
		local cY = G.fxColor(item.fx, BUTTER)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local W = 6 * sz
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.3
		local crust = S.part({ size = Vector3.new(W, 0.7, W), color = cC, life = L })
		local soft = S.part({ size = Vector3.new(W - 0.8, 0.74, W - 0.8), color = cB, mat = "Sand", life = L })
		local butter = S.part({ size = Vector3.new(W * 0.45, 0.2, W * 0.45), color = cY, life = L })
		local st = { pos = P + UP * 11, flip = 0 }
		S.loop(function(dt, t)
			if not crust.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(st.flip, 0, 0)
			crust.CFrame = cf
			soft.CFrame = cf
			butter.CFrame = cf * CFrame.new(0, 0.45, 0) * CFrame.Angles(0, 0.4, 0)
			return true
		end, L)
		S.say(crust, "TESTA O... BURRO?", cY, 0.9)
		S.warn(P, W * 0.6, 1.25, cY)
		-- gira in aria come una moneta lanciata
		S.anim(1.0, function(a)
			st.flip = a * math.pi * 5
			st.pos = P + UP * (11 + math.sin(a * math.pi) * 2)
		end, function()
			-- burro in giu' (un numero dispari di mezzi giri)
			st.flip = math.pi
		end)
		S.seq({
			{ 1.05, function()
				if not u.alive then
					return
				end
				local from = st.pos
				S.anim(0.2, function(a)
					st.pos = from:Lerp(P + UP * 0.5, a * a)
				end, function()
					S.show("label", P + UP * 6, { tx = "SPLAT!", c = cY, size = 1.3 })
					S.say(P + UP * 7, "SEMPRE DAL LATO DEL BURRO!", cC, 1)
					S.fx("thud", { pos = P, r = 4 })
					if u.alive then
						S.hit(u, P, W * 0.6, 9 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = w })
					end
					local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.06, W * 1.3, W * 1.3), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = cY, mat = "Glass", transp = 0.3, life = 1.8 })
					S.warn(P, W * 0.65, 0.6, cY)
					G.after(0.6, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCIVOLONE!", c = cY, size = 1 })
						S.show("sparkle", P + UP, { c = cY, n = 8 })
						local _, list = S.hit(u, P, W * 0.65, 3 * k, { knock = 28, up = 8, fx = item.fx, bag = w })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
						S.fade(pool, 0.6)
					end, "toast scivolone")
				end)
			end },
			{ 2.2, function()
				S.fade(crust, 0.4)
				S.fade(soft, 0.4)
				S.fade(butter, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			burro(ps, item, w)
		end,
	}
end
