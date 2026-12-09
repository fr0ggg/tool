-- FUCILE TRANQUILLANTE (stella J, shoot): i dardi che fanno sbadigliare restano. Al primo colpo e poi
-- ogni tre il nemico fa "UAAAH..." e sopra la sua testa si formano tre grosse Z blu, una piu' grande
-- dell'altra: il sonno PESA! Ogni Z ha il suo cerchio d'avviso e poi gli cade in testa, "Z!", "ZZ!"...
-- la terza, la piu' grossa, lo stende: "RONF...", gli spunta un cuscino sotto la guancia e dorme un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(110, 150, 255)
	local LILAC = Color3.fromRGB(190, 160, 255)
	local PILLOW = Color3.fromRGB(245, 245, 255)
	local WORDS = { "Z!", "ZZ!", "RONF..." }

	-- una Z fatta di tre sbarre (sopra, diagonale, sotto)
	local function makeZ(s, col)
		local life = 3.4
		return {
			S.part({ size = Vector3.new(2 * s, 0.45 * s, 0.45 * s), color = col, neon = true, life = life }),
			S.part({ size = Vector3.new(2.6 * s, 0.45 * s, 0.45 * s), color = col, neon = true, life = life }),
			S.part({ size = Vector3.new(2 * s, 0.45 * s, 0.45 * s), color = col, neon = true, life = life }),
			s = s,
		}
	end
	local function placeZ(z, cf)
		local s = z.s
		z[1].CFrame = cf * CFrame.new(0, 1 * s, 0)
		z[2].CFrame = cf * CFrame.Angles(0, 0, math.rad(-45)) * CFrame.new(0, 0, 0)
		z[3].CFrame = cf * CFrame.new(0, -1 * s, 0)
	end

	local function nap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BLUE)
		local face = G.flatDir(G.pos(e), G.pos(u))
		if face.Magnitude < 0.1 then
			face = Vector3.new(0, 0, 1)
		end
		S.say(G.pos(e) + UP * 4, "UAAAH...", LILAC, 1)
		S.show("glyphs", G.pos(e) + UP * 3, { tx = "z", c = LILAC, n = 5 })
		local zs = {}
		local function drop(i)
			if not (u.alive and e.alive) then
				return
			end
			local s = 0.7 + i * 0.35
			local z = makeZ(s, i == 3 and c or LILAC)
			zs[i] = z
			local P = S.ground(G.pos(e))
			local top = P + UP * (13 + i * 2)
			placeZ(z, CFrame.lookAt(top, top + face))
			S.warn(P, 2.5 + i * 0.6, 0.7, c)
			-- la Z dondola un attimo in aria, poi cade
			S.anim(0.6, function(a)
				placeZ(z, CFrame.lookAt(top, top + face) * CFrame.Angles(0, 0, math.sin(a * 12) * 0.2))
			end, function()
				S.anim(0.18, function(a)
					local p = top:Lerp(P + UP * (2 + s), a * a)
					placeZ(z, CFrame.lookAt(p, p + face))
				end, function()
					if not u.alive then
						return
					end
					local last = i == 3
					S.show("label", P + UP * (6 + i), { tx = WORDS[i], c = last and c or LILAC, size = 0.8 + i * 0.2 })
					S.fx("thud", { pos = P, r = 2 + i })
					local _, list = S.hit(u, P, 2.5 + i * 0.6, (2 + i * 2) * k, { knock = 4, slow = last and nil or 1, fx = item.fx, bag = w })
					if last then
						for j = 1, #list do
							local t = list[j].u
							S.status(t, "sleep", 1.6, 1, u)
							local pil = S.part({ size = Vector3.new(2.6, 0.8, 1.8), color = PILLOW, mat = "Fabric", life = 1.8,
								cf = CFrame.lookAt(S.ground(G.pos(t)) + UP * 0.4, S.ground(G.pos(t)) + UP * 0.4 + face) })
							S.fade(pil, 1.8)
						end
						S.show("bubble", P + UP * 4, { c = LILAC, n = 6 })
						-- le Z volano via verso il cielo
						for j = 1, 3 do
							local zz = zs[j]
							if zz then
								local base = zz[1].Position + UP * 0.5
								S.anim(1, function(a)
									local p = base + UP * a * 8 + face:Cross(UP) * math.sin(a * 6 + j) * 1.5
									if zz[1].Parent then
										placeZ(zz, CFrame.lookAt(p, p + face))
									end
								end, function()
									for q = 1, 3 do
										S.fade(zz[q], 0.3)
									end
								end)
							end
						end
					end
				end)
			end)
		end
		S.seq({
			{ 0.2, function() drop(1) end },
			{ 0.75, function() drop(2) end },
			{ 1.35, function() drop(3) end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.zzzT or -10) < 3.2 then
				return
			end
			w.zzzT = G.now()
			nap(ps, item, w)
		end,
	}
end
