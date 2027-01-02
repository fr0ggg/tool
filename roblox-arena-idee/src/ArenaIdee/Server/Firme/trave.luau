-- TRAVE (stella I, mischia): le travate normali restano. Al primo colpo e poi ogni quarto, dal cielo
-- cala una putrella gigante sul nemico: "CARICO SOSPESO!" (grande cerchio d'avviso). Si infila su un
-- perno piantato nel terreno, "CLANG!", e comincia a girare come un tornello impazzito sempre piu' veloce:
-- il primo giro spazza, il secondo butta tutti a terra, "TUTTI GIU'!". Poi schizza in cielo e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function turnstile(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e or (item.traveFino or 0) > G.now() then
			return
		end
		item.traveFino = G.now() + 3.5
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.9, 1.5)
		local orange = item.colors[1] or Color3.fromRGB(235, 120, 30)
		local rust = item.colors[2] or Color3.fromRGB(150, 70, 40)
		local c = G.fxColor(item.fx, orange)
		local P = S.ground(G.pos(e))
		local L = 13 * sz
		local R = L / 2 + 0.5
		local post = S.part({ shape = "Cylinder", size = Vector3.new(4, 1, 1), color = rust, mat = "Metal", life = 3.2,
			cf = CFrame.new(P + UP * 2) * CFrame.Angles(0, 0, math.rad(90)) })
		local web = S.part({ size = Vector3.new(L, 1.6, 0.3), color = orange, mat = "Metal", life = 3.2 })
		local fl = {}
		for i = 1, 2 do
			fl[i] = S.part({ size = Vector3.new(L, 0.25, 1.3), color = orange, mat = "Metal", life = 3.2 })
		end
		local st = { y = 22, ang = 0, vel = 0 }
		S.loop(function(dt)
			if not web.Parent then
				return false
			end
			st.ang = st.ang + st.vel * dt
			local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(0, st.ang, 0)
			web.CFrame = cf
			fl[1].CFrame = cf * CFrame.new(0, 0.8, 0)
			fl[2].CFrame = cf * CFrame.new(0, -0.8, 0)
			return true
		end, 3.2)
		S.warn(P, R, 0.85, c)
		S.say(P + UP * 9, "CARICO SOSPESO!", c, 0.8)
		S.anim(0.75, function(a)
			st.y = 22 - 19.5 * a * a
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLANG!", c = Color3.new(1, 1, 1), size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 2.5, 3 * k, { knock = 5, stun = 0.4, fx = item.fx, bag = w })
				S.warn(P, R, 0.7, c)
				S.anim(1.6, function(a)
					st.vel = 3 + 11 * a
				end)
			end },
			{ 1.5, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "VRRUM!", c = orange, size = 0.9 })
					S.hit(u, P, R, 5 * k, { knock = 12, fx = item.fx, bag = w })
					S.warn(P, R, 0.6, c)
				end
			end },
			{ 2.1, function()
				if u.alive then
					S.show("label", P + UP * 6, { tx = "TUTTI GIU'!", c = c, size = 1.2 })
					S.show("ring", P, { c = orange, r = R })
					S.hit(u, P, R, 6 * k, { knock = 40, up = 14, stun = 0.5, fx = item.fx, bag = w })
				end
			end },
			{ 2.4, function()
				S.fade(post, 0.3)
				S.anim(0.6, function(a)
					st.y = 2.5 + 30 * a * a
				end, function()
					S.remove(web)
					S.remove(fl[1])
					S.remove(fl[2])
				end)
				S.show("sparkle", P + UP * 3, { c = orange, n = 8 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			turnstile(ps, item, w)
		end,
	}
end
