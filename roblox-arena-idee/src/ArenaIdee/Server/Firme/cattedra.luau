-- CATTEDRA (stella K, build): il fortino della cattedra dove barricarsi resta. In piu' davanti a te sale
-- da terra una cattedra col piano verde, girata verso il nemico: "UN PO' DI ORDINE!". A terra si accende
-- la corsia, poi i suoi tre cassetti escono uno dall'altro come un cannocchiale, "CASSETTO! CASSETTO!",
-- spingendo chi c'e' in mezzo, e l'ultimo arriva dritto sul nemico: "IN ORDINE!", e lo spedisce lontano.
-- Poi i cassetti rientrano tutti insieme, "CLAC!", e la cattedra torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 70, 45)
	local FELT = Color3.fromRGB(50, 130, 80)
	local KNOB = Color3.fromRGB(220, 190, 90)
	local W = { 2.6, 2.1, 1.6 }
	local H = { 1.3, 1.05, 0.8 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cF = item.colors[2] or FELT
			local c = G.fxColor(item.fx, KNOB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or dir
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 4)
				local P = S.ground(e and G.pos(e) or (A + d * 14))
				local D = math.clamp((P - A).Magnitude - 1.5, 4, 22)
				local seg = D / 3
				local face = S.face(A, d)
				local L = 3.2
				local body = S.part({ size = Vector3.new(5, 3, 3), color = cW, mat = "Wood", life = L })
				local top = S.part({ size = Vector3.new(5.6, 0.3, 3.6), color = cF, mat = "Fabric", life = L })
				local drawers, knobs = {}, {}
				for i = 1, 3 do
					drawers[i] = S.part({ size = Vector3.new(W[i], H[i], seg), color = cW, mat = "WoodPlanks", transp = 1, life = L })
					knobs[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = KNOB, mat = "Metal", transp = 1, life = L })
				end
				local st = { y = -3.2, ext = { 0, 0, 0 } }
				local function tip(i)
					local s = 0
					for j = 1, i do
						s = s + st.ext[j] * seg
					end
					return s
				end
				S.loop(function()
					if not body.Parent then
						return false
					end
					local base = face * CFrame.new(0, st.y, 0)
					body.CFrame = base * CFrame.new(0, 1.5, 0)
					top.CFrame = base * CFrame.new(0, 3.15, 0)
					for i = 1, 3 do
						-- il fronte del cassetto i sta a tip(i) davanti alla cattedra (-Z locale = verso il nemico)
						local z = 1.5 + tip(i)
						drawers[i].CFrame = base * CFrame.new(0, 1.6, -(z - seg / 2))
						knobs[i].CFrame = base * CFrame.new(0, 1.6, -(z + 0.2))
						local show = st.ext[i] > 0.02
						drawers[i].Transparency = show and 0 or 1
						knobs[i].Transparency = show and 0 or 1
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3.2 + 3.2 * S.ease.back(a)
				end)
				S.say(top, "UN PO' DI ORDINE!", cF, 0.9)
				local front = A + d * 1.5
				S.fx("line", { from = front + UP * 0.2, to = P + UP * 0.2, c = c, w = 2.6 })
				S.warn(A:Lerp(P, 0.55), 2.6, 0.75, c)
				S.warn(P, 3, 1.2, c)
				local seen = {}
				local function slide(i, last)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local prev = front + d * tip(i) + UP * 1.6
					S.show("label", prev + UP * 3, { tx = last and "IN ORDINE!" or "CASSETTO!", c = last and c or cF, size = last and 1.2 or 0.7 })
					S.anim(0.15, function(a)
						st.ext[i] = a
						local now = front + d * tip(i) + UP * 1.6
						if not last and u.alive then
							S.sweep(u, prev, now, 1.6, 2 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
						end
						prev = now
					end, function()
						if last and u.alive then
							S.shake(P, 0.5)
							S.hit(u, P, 3, 8 * k, { knock = 34, up = 12, stun = 0.4, fx = item.fx, bag = rec })
						end
					end)
				end
				S.seq({
					{ 0.75, function()
						slide(1, false)
					end },
					{ 1.0, function()
						slide(2, false)
					end },
					{ 1.25, function()
						slide(3, true)
					end },
					{ 1.95, function()
						S.show("label", front + UP * 4, { tx = "CLAC!", c = cW, size = 0.9 })
						S.anim(0.2, function(a)
							for i = 1, 3 do
								st.ext[i] = 1 - a
							end
						end)
					end },
					{ 2.35, function()
						S.say(top, "TUTTI AL POSTO!", cF, 0.6)
						S.anim(0.4, function(a)
							st.y = -3.4 * a
						end)
					end },
					{ 2.75, function()
						S.fade(body, 0.3)
						S.fade(top, 0.3)
					end },
				})
			end, "cattedra")
		end,
	}
end
